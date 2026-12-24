#include "world.hpp"
#include <algorithm>
#include <cstring>
namespace x40 {
static bool rd(const std::string &p, void *d, size_t n) { FILE *f = fopen(p.c_str(), "rb"); if (!f) return false; size_t k = fread(d, 1, n, f); fclose(f); return k == n; }
static bool raster(const Json &j, const std::string &dir, Raster &r, std::string &err) { if (j.t != Json::Obj) return true; r.n = (int)j["n"].num(); r.x0 = j["x0"].num(); r.y0 = j["y0"].num(); r.dx = j["dx"].num(1); r.k = j["k"].num(.01); r.v.resize((size_t)r.n*r.n); if (!rd(dir+"/"+j["file"].str(), r.v.data(), r.v.size()*2)) { err = "field: cannot read "+j["file"].str(); return false; } return true; }
bool World::load(const std::string &dir, std::string &err) {
    Json j; if (!Json::load(dir+"/field.json", j, err)) return false; flat = false; id = j["id"].str(); name = j["name"].str(); lat = j["origin"][0].num(); lon = j["origin"][1].num(); alt0 = j["alt0"].num();
    if (!raster(j["near"], dir, near, err) || !raster(j["far"], dir, far, err) || !raster(j["top"], dir, top, err) || !raster(j["deck"], dir, deck, err) || !raster(j["under"], dir, under, err)) return false;
    if (j.has("surface")) { surf.resize((size_t)near.n*near.n); if (!rd(dir+"/"+j["surface"].str(), surf.data(), surf.size())) { err = "field: cannot read surface"; return false; } }
    if (j.has("treemask")) { tmask.resize(((size_t)top.n*top.n+7)/8); if (!rd(dir+"/"+j["treemask"].str(), tmask.data(), tmask.size())) { err = "field: cannot read tree mask"; return false; } }
    const Json &r = j["runway"]; rw_e = r["e"].num(); rw_n = r["n"].num(); rw_hdg = r["hdg"].num(); rw_len = r["len"].num(); rw_wid = r["wid"].num(); rw_mu = r["mu"].num(.05); rw_rough = r["rough"].num(.004); rw_mat = (int)r["mat"].num();
    pilot_e = j["pilot"][0].num(); pilot_n = j["pilot"][1].num();
    starts.clear(); for (auto &s : j["starts"].a) starts.push_back({s["name"].str(), s["e"].num(), s["n"].num(), s["hdg"].num()}); if (starts.empty()) starts.push_back({"runway", rw_e, rw_n, rw_hdg});
    for (auto &w : j["wires"].a) { Wire q; q.p = w["p"].vec(); q.r = w["r"].num(.02); for (int k = 0; k < 3; k++) { q.lo[k] = 1e9; q.hi[k] = -1e9; } for (size_t i = 0; i < q.p.size(); i++) { q.lo[i%3] = std::min(q.lo[i%3], q.p[i]-1); q.hi[i%3] = std::max(q.hi[i%3], q.p[i]+1); } wires.push_back(q); }
    for (auto &z : j["zones"].a) { Zone q; q.name = z["name"].str(); q.rule = z["rule"].str(); q.kind = (int)z["kind"].num(); q.limit = z["limit"].num(); auto v = z["p"].vec(); q.p.assign(v.begin(), v.end()); q.x0 = q.y0 = 1e9; q.x1 = q.y1 = -1e9; for (size_t i = 0; i+1 < q.p.size(); i += 2) { q.x0 = std::min<double>(q.x0, q.p[i]); q.x1 = std::max<double>(q.x1, q.p[i]); q.y0 = std::min<double>(q.y0, q.p[i+1]); q.y1 = std::max<double>(q.y1, q.p[i+1]); } zones.push_back(q); }
    return true;
}
int World::surface(double E, double N) const { if (surf.empty() || !near.inside(E, N)) return 0; int i = (int)((E-near.x0)/near.dx+.5), j = (int)((N-near.y0)/near.dx+.5); return surf[(size_t)j*near.n+i]; }
double World::ground(double E, double N) const { if (flat) return 0; return near.inside(E, N) ? near.at(E, N) : far.ok() ? far.at(E, N) : alt0; }
Ground World::at(double N, double E) const {
    Ground g; if (flat) return g; if (near.inside(E, N)) g.h = near.at(E, N, &g.nE, &g.nN); else if (far.ok()) g.h = far.at(E, N, &g.nE, &g.nN); else g.h = alt0;
    // surface codes: 0 grass 1 trees 2 asphalt 3 road 4 water 5 gravel 6 concrete 7 mown grass runway
    g.mat = surface(E, N); static const double mu[8] = {.11, .25, .03, .035, 0, .10, .035, .07}, ro[8] = {.025, .06, .004, .005, 0, .03, .005, .012}; g.mu_roll = mu[g.mat & 7]; g.rough = ro[g.mat & 7]; g.water = g.mat == 4;
    double c = cos(rw_hdg*D2R), s = sin(rw_hdg*D2R), de = E-rw_e, dn = N-rw_n, al = de*s+dn*c, ac = de*c-dn*s; if (fabs(al) < rw_len/2 && fabs(ac) < rw_wid/2) { g.mu_roll = rw_mu; g.rough = rw_rough; g.mat = rw_mat; g.water = false; }
    return g;
}
double World::topAt(double E, double N) const { double g = ground(E, N); if (flat || !top.ok() || !top.inside(E, N)) return g; return std::max(g, g+top.near(E, N)); }
int World::hit(double E, double N, double alt, double r) const {
    if (flat) return 0;
    if (top.ok() && top.inside(E, N)) { double h = top.near(E, N); if (h > 1.2 && alt < ground(E, N)+h) { size_t i = (size_t)((N-top.y0)/top.dx+.5)*top.n+(size_t)((E-top.x0)/top.dx+.5); return !tmask.empty() && (tmask[i>>3]>>(7-(i&7))&1) ? X40_CRASH_TREE : X40_CRASH_BUILDING; } }
    if (deck.ok() && deck.inside(E, N)) { double d = deck.near(E, N); if (d > -50 && alt < d+.8 && alt > under.near(E, N)) return X40_CRASH_BRIDGE; }
    for (auto &w : wires) if (E > w.lo[0] && E < w.hi[0] && N > w.lo[1] && N < w.hi[1] && alt > w.lo[2] && alt < w.hi[2]) for (size_t i = 0; i+5 < w.p.size(); i += 3) { const double *a = &w.p[i], *b = a+3; double ab[3] = {b[0]-a[0], b[1]-a[1], b[2]-a[2]}, ap[3] = {E-a[0], N-a[1], alt-a[2]}, L2 = ab[0]*ab[0]+ab[1]*ab[1]+ab[2]*ab[2], t = clampd((ab[0]*ap[0]+ab[1]*ap[1]+ab[2]*ap[2])/(L2+1e-9), 0, 1), d2 = 0; for (int k = 0; k < 3; k++) { double q = ap[k]-t*ab[k]; d2 += q*q; } if (d2 < (r+w.r)*(r+w.r)) return X40_CRASH_WIRE; }
    return 0;
}
static bool inPoly(const std::vector<float> &p, double x, double y) { bool c = false; size_t n = p.size()/2; for (size_t i = 0, j = n-1; i < n; j = i++) { double xi = p[2*i], yi = p[2*i+1], xj = p[2*j], yj = p[2*j+1]; if ((yi > y) != (yj > y) && x < (xj-xi)*(y-yi)/(yj-yi)+xi) c = !c; } return c; }
static double polyDist(const std::vector<float> &p, double x, double y) { double m = 1e18; size_t n = p.size()/2; for (size_t i = 0, j = n-1; i < n; j = i++) { double ax = p[2*j], ay = p[2*j+1], bx = p[2*i]-ax, by = p[2*i+1]-ay, t = clampd(((x-ax)*bx+(y-ay)*by)/(bx*bx+by*by+1e-9), 0, 1), dx = x-ax-t*bx, dy = y-ay-t*by; m = std::min(m, dx*dx+dy*dy); } return sqrt(m); }
/* worst airspace condition at a point.  Cautions: 10 m below a height limit, 30 m before leaving the field area, 50 m before a prohibited zone. */
void World::airspace(double E, double N, double agl, int &lvl, int &zone, int &reason, double &dist, double &limit) const {
    lvl = 0; zone = -1; reason = X40_AR_NONE; dist = 1e9; limit = 121.92; bool anyField = false, inField = false; double fd = 1e9; int fi = -1;
    auto raise = [&](int l, int z, int r, double d) { if (l > lvl || (l == lvl && l > 0 && d < dist)) { lvl = l; zone = z; reason = r; dist = d; } };
    int hz = -1; for (size_t i = 0; i < zones.size(); i++) { const Zone &z = zones[i]; if (z.p.size() < 6) continue;
        if (z.kind == X40_ZONE_FIELD) { anyField = true; bool in = inPoly(z.p, E, N); double d = polyDist(z.p, E, N); if (in) { inField = true; fi = (int)i; fd = d; if (z.limit < limit) { limit = z.limit; hz = (int)i; } } else if (!inField && d < fd) { fd = d; fi = (int)i; } continue; }
        if (E < z.x0-60 || E > z.x1+60 || N < z.y0-60 || N > z.y1+60) continue; bool in = inPoly(z.p, E, N);
        if (z.kind == X40_ZONE_HEIGHT) { if (in && z.limit < limit) { limit = z.limit; hz = (int)i; } continue; }
        if (z.kind == X40_ZONE_PROHIBITED) { double d = polyDist(z.p, E, N); if (in) raise(X40_AS_WARNING, (int)i, X40_AR_PROHIBITED, -d); else if (d < 50) raise(X40_AS_CAUTION, (int)i, X40_AR_PROHIBITED, d); } }
    if (agl > limit) raise(X40_AS_WARNING, hz, X40_AR_HEIGHT, limit-agl); else if (agl > limit-10) raise(X40_AS_CAUTION, hz, X40_AR_HEIGHT, limit-agl);
    if (anyField && agl > .5) { if (!inField) raise(X40_AS_WARNING, fi, X40_AR_LEFT_FIELD, -fd); else if (fd < 30) raise(X40_AS_CAUTION, fi, X40_AR_LEFT_FIELD, fd); }
}
}
