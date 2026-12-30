#include "structure.hpp"
#include <algorithm>
#include <cstring>
namespace x40 {
bool Structure::load(const std::string &dir) {
    ok = false; id.clear(); name.clear(); pla.clear(); cutx.clear(); box.clear(); el.clear(); grp.clear(); amp.clear(); rec.clear(); anti.clear(); Json j; std::string e; if (!Json::load(dir+"/struct.json", j, e)) return false;
    for (auto &p : j["parts"].a) { id.push_back(p["id"].str()); name.push_back(p["name"].str()); pla.push_back((int)p["pla"].num()); cutx.push_back(p["cut"].num()); box.push_back({p["x0"].num(), p["x1"].num(), p["y0"].num(), p["y1"].num()}); amp.push_back(p["amp"].vec()); rec.push_back(p["rec"].vec()); }
    np = (int)id.size(); gg = j["g"].vec(); ampr = j["amp_rib"].vec(); recr = j["rec_rib"].vec(); lim_break = j["lim_break"].num(1.25); L4 = j["L4"].num(); Ld = j["Ld"].num(1); MB1 = j["MB1"].num(1); kup = j["kup"].num(.285); krib = j["krib"].num(0); { auto y = j["ymom"].vec(); if (y.size() != 12) return false; for (int i = 0; i < 12; i++) ymom[i] = y[i]; }
    for (auto &g : j["groups"].a) grp.push_back({(int)g["part"].num(), (int)g["rib"].num(), (int)g["i0"].num(), (int)g["n"].num()}); for (auto &a : j["anti"].a) anti.push_back((int)a.num()); nl = (int)anti.size(); ne = (int)j["ne"].num();
    if (np < 1 || np > MP || nl != 86 || ne < 1 || gg.size() < 2) return false;
    FILE *f = fopen((dir+"/struct.bin").c_str(), "rb"); if (!f) return false; std::vector<float> h(ne*5); C.resize((size_t)nl*ne*6); bool r = fread(h.data(), 4, h.size(), f) == h.size() && fread(C.data(), 4, C.size(), f) == C.size(); fclose(f); if (!r) return false;
    for (int i = 0; i < ne; i++) el.push_back({h[i*5], h[i*5+1], h[i*5+2], h[i*5+3], (int)h[i*5+4]&1, ((int)h[i*5+4]&2) != 0}); for (auto &g : grp) for (int i = g.i0; i < g.i0+g.n && i < ne; i++) el[i].part = g.part; if (j.has("loc")) { lk = j["loc"]["k"].num(lk); lp = j["loc"]["p"].num(lp); } S.resize(ne*6); An.resize(ne*6); ix.resize(ne); reset(); return ok = true; }
void Structure::reset() { memset(skin, 0, sizeof skin); memset(rib, 0, sizeof rib); memset(peak, 0, sizeof peak); memset(peak_rib, 0, sizeof peak_rib); top = top_rib = 0; top_part = peak_part = -1; ptop = ptop_rib = 0; geq = peak_g = peak_t = 0; }
/* order of the loads in struct.bin (unit): s Fz, Fx [10 N], Mc [1 N m] of the 12 strips from the root out; local pressure at 10 deg and its change (1000 Pa); wheels up, forward, out; nose up, forward; thrust (10 N each);
   then the same for the antisymmetric part: 36 strip loads, wheels up, forward, out, nose to the right */
void Structure::eval(const Aircraft &A, const Plant &P, double q, double temp, double t) {
    if (!ok || A.nw != 24) return; float x[86] = {0}; double half = 0, mr = 0, ml = 0;
    for (int i = 0; i < 12; i++) { int r = 12+i, l = 11-i; double zr = -P.sfz[r], zl = -P.sfz[l]; half += .5*(zr+zl); mr += zr*ymom[i]; ml += zl*ymom[i]; x[i*3] = .05*(zr+zl); x[i*3+1] = .05*(P.sfx[r]+P.sfx[l]); x[i*3+2] = .5*(P.smc[r]+P.smc[l]); x[45+i*3] = .05*(zr-zl); x[45+i*3+1] = .05*(P.sfx[r]-P.sfx[l]); x[45+i*3+2] = .5*(P.smc[r]-P.smc[l]); }
    { double Q = q/1000, w = clampd((half/std::max(Q, 1e-3)-L4)/Ld, -2, 2.2), h = clampd((w+.6)/.6, 0, 1); x[36] = h*Q; x[37] = h*Q*(w-1); }
    const double *R = P.wF[2], *L = P.wF[1], *N = P.wF[0]; double fr[3] = {R[1], R[0], -R[2]}, fl[3] = {-L[1], L[0], -L[2]};       // out, forward, up
    x[38] = .05*(fr[2]+fl[2]); x[39] = .05*(fr[1]+fl[1]); x[40] = .05*(fr[0]+fl[0]); x[41] = -.1*N[2]; x[42] = .1*N[0]; x[43] = .05*(P.T[0]+P.T[1]); x[44] = 0;
    x[81] = .05*(fr[2]-fl[2]); x[82] = .05*(fr[1]-fl[1]); x[83] = .05*(fr[0]-fl[0]); x[84] = .1*N[1];
    std::fill(S.begin(), S.end(), 0.f); std::fill(An.begin(), An.end(), 0.f); const int m = ne*6;
    for (int l = 0; l < nl; l++) { float v = x[l]; if (v == 0) continue; const float *c = &C[(size_t)l*m]; float *o = anti[l] ? An.data() : S.data(); for (int i = 0; i < m; i++) o[i] += v*c[i]; }
    const double kg = 1+krib*std::max(-N[2], std::max(fr[2], fl[2]));                                     // ribs under a concentrated wheel load: large deflections raise them more than the linear model says
    kT = 1-A.warm_k*std::max(0.0, temp-A.warm_T0); kT = std::max(kT, .2); double up[2] = {0, 0}; { double d0 = std::min(P.e_def[0], P.e_def[2]), d1 = std::min(P.e_def[1], P.e_def[3]), d = -std::min(d0, d1)/24; up[0] = up[1] = 1+kup*clampd(d, 0, 1); }
    double g_[2] = {ml/MB1*up[0], mr/MB1*up[1]}; geq = std::max(g_[0], g_[1]); top = top_rib = 0; top_part = -1;
    for (int s = 0; s < 2; s++) { float sg = s ? 1.f : -1.f;                                                 // 0 left, 1 right
        for (int i = 0; i < ne; i++) { const float *a = &S[i*6], *b = &An[i*6]; float v[6]; for (int j = 0; j < 6; j++) v[j] = a[j]+sg*b[j]; const El &e = el[i]; float I = 0;
            for (int f = 0; f < 2; f++) { float z = f ? -1.f : 1.f, sc = v[0]+z*v[3], sa = v[1]+z*v[4], tt = v[2]+z*v[5], i1 = sa > 0 ? sa/e.a : -sa/(1.5f*e.a); if (e.flat) { float p = sqrtf(.25f*(sa-sc)*(sa-sc)+tt*tt), mx = .5f*(sa+sc)+p; I = std::max(I, std::max(std::max(mx, 0.f)/e.a, sa > 0 ? sa/e.a : -sa/(1.5f*e.a))); } else { float i2 = sc > 0 ? sc/e.c : -sc/(1.5f*e.a), p = std::max(sc, 0.f)/e.c, r = tt/e.s; I = std::max(I, std::max(std::max(i1, i2), sqrtf(p*p+r*r))); } } if (e.loc) { double q = lk*pow((double)I, lp); I = (float)(std::min((double)I, q)/itp(gg, amp[e.part], std::max(g_[s], 0.0))); } ix[i] = I; }
        double gs = std::max(g_[s], 0.0); float rm = 0; 
        for (auto &g : grp) { float ca = 0, v = 0; for (int n = 0; n < g.n; n++) { int b = -1; float bv = -1; for (int i = g.i0; i < g.i0+g.n; i++) if (ix[i] > bv) { bv = ix[i]; b = i; } if (b < 0) break; v = bv; ca += el[b].area; ix[b] = -1; if (ca >= 20.f) break; }          // exceeded on 0.2 cm2
            double k_ = 1/(pla[g.part] ? kT : 1.0); if (g.rib) { rib[s][g.part] = std::max((double)v*itp(gg, ampr, gs)*kg, 0.0)*k_; rm = std::max(rm, rib[s][g.part]); } else skin[s][g.part] = std::max((double)v*itp(gg, amp[g.part], gs), itp(gg, rec[g.part], gs))*k_; }
        float rr = itp(gg, recr, gs)/kT; if (rr > rm) for (int p = 0; p < np; p++) if (id[p] == "I3") rib[s][p] = std::max(rib[s][p], rr);
        for (int p = 0; p < np; p++) { peak[s][p] = std::max(peak[s][p], skin[s][p]); peak_rib[s][p] = std::max(peak_rib[s][p], rib[s][p]); if (skin[s][p] > top) { top = skin[s][p]; top_part = p; top_side = s; } top_rib = std::max(top_rib, rib[s][p]); } }
    if (top > ptop) { ptop = top; peak_t = t; peak_g = P.nzv; peak_part = top_part; peak_side = top_side; } ptop_rib = std::max(ptop_rib, top_rib); }
}
