#include "asmsim.h"
#include <cmath>
#include <vector>
#include <algorithm>
namespace {
struct V3 { float x, y, z; };
inline V3 operator+(V3 a, V3 b) { return {a.x+b.x, a.y+b.y, a.z+b.z}; }
inline V3 operator-(V3 a, V3 b) { return {a.x-b.x, a.y-b.y, a.z-b.z}; }
inline V3 operator*(V3 a, float k) { return {a.x*k, a.y*k, a.z*k}; }
inline float dot(V3 a, V3 b) { return a.x*b.x + a.y*b.y + a.z*b.z; }
inline V3 cross(V3 a, V3 b) { return {a.y*b.z-a.z*b.y, a.z*b.x-a.x*b.z, a.x*b.y-a.y*b.x}; }
inline float len(V3 a) { return std::sqrt(dot(a, a)); }
struct Q4 { float x, y, z, w; };
inline Q4 mul(Q4 a, Q4 b) { return {a.w*b.x+a.x*b.w+a.y*b.z-a.z*b.y, a.w*b.y-a.x*b.z+a.y*b.w+a.z*b.x, a.w*b.z+a.x*b.y-a.y*b.x+a.z*b.w, a.w*b.w-a.x*b.x-a.y*b.y-a.z*b.z}; }
inline Q4 norm(Q4 q) { float n = 1 / std::sqrt(q.x*q.x+q.y*q.y+q.z*q.z+q.w*q.w); return {q.x*n, q.y*n, q.z*n, q.w*n}; }
struct M3 { V3 a, b, c; V3 operator*(V3 v) const { return a*v.x + b*v.y + c*v.z; } };
inline M3 mat(Q4 q) { return {{1-2*(q.y*q.y+q.z*q.z), 2*(q.x*q.y+q.w*q.z), 2*(q.x*q.z-q.w*q.y)}, {2*(q.x*q.y-q.w*q.z), 1-2*(q.x*q.x+q.z*q.z), 2*(q.y*q.z+q.w*q.x)}, {2*(q.x*q.z+q.w*q.y), 2*(q.y*q.z-q.w*q.x), 1-2*(q.x*q.x+q.y*q.y)}}; }
inline V3 rotv(Q4 q) { if (q.w < 0) q = {-q.x, -q.y, -q.z, -q.w}; V3 v{q.x, q.y, q.z}; float s = len(v); if (s < 1e-7f) return v * 2.f; return v * (2 * std::atan2(s, q.w) / s); }
inline Q4 turn(Q4 q, V3 w) { float a = len(w); if (a < 1e-9f) return q; V3 u = w * (std::sin(a * .5f) / a); return norm(mul({u.x, u.y, u.z, std::cos(a * .5f)}, q)); }
struct Grid { V3 o; float h, ih, sc; int n[3]; const signed char *q; V3 hi;
    // trilinear distance and its slope; far outside the box the part cannot be touched
    inline bool at(V3 p, float &d, V3 *g) const { float fx = (p.x-o.x)*ih, fy = (p.y-o.y)*ih, fz = (p.z-o.z)*ih; if (!(fx >= 0 && fy >= 0 && fz >= 0)) return false; int x = (int)fx, y = (int)fy, z = (int)fz; if (x >= n[0]-1 || y >= n[1]-1 || z >= n[2]-1) return false; fx -= x; fy -= y; fz -= z;
        const signed char *c = q + x + (size_t)n[0] * (y + (size_t)n[1] * z); int X = 1, Y = n[0]; size_t Z = (size_t)n[0] * n[1]; float a = c[0], b = c[X], e = c[Y], f = c[Y+X], a2 = c[Z], b2 = c[Z+X], e2 = c[Z+Y], f2 = c[Z+Y+X];
        float k00 = a+(b-a)*fx, k10 = e+(f-e)*fx, k01 = a2+(b2-a2)*fx, k11 = e2+(f2-e2)*fx, k0 = k00+(k10-k00)*fy, k1 = k01+(k11-k01)*fy; d = (k0+(k1-k0)*fz)*sc;
        if (g) { float gx = ((b-a)*(1-fy)+(f-e)*fy)*(1-fz)+((b2-a2)*(1-fy)+(f2-e2)*fy)*fz, gy = (k10-k00)*(1-fz)+(k11-k01)*fz, gz = k1-k0; float l = std::sqrt(gx*gx+gy*gy+gz*gz); if (l < 1e-3f) return false; *g = {gx/l, gy/l, gz/l}; } return true; } };
}
struct AsmSim { std::vector<Grid> g; std::vector<int> on; std::vector<V3> r; std::vector<float> al; V3 c{0,0,0}; float k2 = 100, rad = 10; V3 x{0,0,0}, v{0,0,0}, w{0,0,0}; Q4 q{0,0,0,1}; bool pl = false; V3 pn{0,0,1}; float pd = 0; std::vector<int> near; std::vector<int> act; int touch = 0; V3 tp{0,0,0};
    // parts whose box the held part can reach from here
    void cand(V3 x_) { act.clear(); for (int i : on) { const Grid &G = g[i]; float R = rad + 2; if (x_.x+R > G.o.x && x_.x-R < G.hi.x && x_.y+R > G.o.y && x_.y-R < G.hi.y && x_.z+R > G.o.z && x_.z-R < G.hi.z) act.push_back(i); } }
    float dist(V3 p, V3 *n) const { float b = 1e9f; for (int i : act) { float d; V3 m; if (g[i].at(p, d, n ? &m : nullptr) && d < b) { b = d; if (n) *n = m; } } return b; }
};
extern "C" {
AsmSim *asm_new(void) { return new AsmSim; }
void asm_free(AsmSim *s) { delete s; }
int asm_grid(AsmSim *s, const float *o, float h, const int *n, const signed char *q, float sc) { Grid G; G.o = {o[0], o[1], o[2]}; G.h = h; G.ih = 1/h; G.sc = sc; for (int i = 0; i < 3; i++) G.n[i] = n[i]; G.q = q; G.hi = {o[0]+h*(n[0]-1), o[1]+h*(n[1]-1), o[2]+h*(n[2]-1)}; s->g.push_back(G); return (int)s->g.size()-1; }
void asm_fixed(AsmSim *s, const int *ids, int n) { s->on.assign(ids, ids+n); }
void asm_plane(AsmSim *s, const float *p, int on) { s->pl = on; s->pn = {p[0], p[1], p[2]}; s->pd = p[3]; }
void asm_body(AsmSim *s, const float *p, int n, const float *c) { s->c = {c[0], c[1], c[2]}; s->r.resize(n); s->al.assign(n, 0); float m = 0, k = 0; for (int i = 0; i < n; i++) { V3 r = V3{p[3*i], p[3*i+1], p[3*i+2]} - s->c; s->r[i] = r; float l = dot(r, r); m = std::max(m, l); k += l; } s->rad = std::sqrt(m); s->k2 = std::max(4.f, n ? k / n : 100.f); s->x = s->c; s->q = {0,0,0,1}; s->v = s->w = {0,0,0}; }
void asm_pose(AsmSim *s, const float *p) { s->x = {p[0], p[1], p[2]}; s->q = norm({p[3], p[4], p[5], p[6]}); s->v = s->w = {0,0,0}; }
float asm_way(AsmSim *s, const float *P, int n, float slack) { std::fill(s->al.begin(), s->al.end(), 0.f); float mx = 0; for (int k = 0; k < n; k++) { V3 x{P[7*k], P[7*k+1], P[7*k+2]}; M3 R = mat(norm({P[7*k+3], P[7*k+4], P[7*k+5], P[7*k+6]})); s->cand(x); for (size_t i = 0; i < s->r.size(); i++) { V3 p = R * s->r[i] + x; float d = s->dist(p, nullptr); if (s->pl) d = std::min(d, dot(s->pn, p) - s->pd); if (d < 0) s->al[i] = std::max(s->al[i], -d); } } for (auto &a : s->al) { mx = std::max(mx, a); a += slack; } return mx; }
float asm_depth(AsmSim *s, const float *P, int wa, float *at) { V3 x{P[0], P[1], P[2]}; M3 R = mat(norm({P[3], P[4], P[5], P[6]})); s->cand(x); float b = 0; for (size_t i = 0; i < s->r.size(); i++) { V3 p = R * s->r[i] + x; float d = s->dist(p, nullptr); if (s->pl) d = std::min(d, dot(s->pn, p) - s->pd); if (wa) d += s->al[i]; if (d < b) { b = d; if (at) { at[0] = p.x; at[1] = p.y; at[2] = p.z; } } } return -b; }
float asm_step(AsmSim *s, const float *T, float dt, float stiff, float amax, float *out) {
    V3 xt{T[0], T[1], T[2]}; Q4 qt = norm({T[3], T[4], T[5], T[6]}); int ns = std::max(1, (int)std::ceil(dt * 600)); float h = dt / ns, wn = stiff, load = 0; s->touch = 0; V3 tp{0,0,0}; float tw = 0;
    for (int z = 0; z < ns; z++) {
        V3 x0 = s->x; Q4 q0 = s->q; float den = 1 / (1 + 2*h*wn + h*h*wn*wn);
        V3 dv = (s->v + (xt - s->x) * (h*wn*wn)) * den - s->v; float a = len(dv); if (a > amax*h) dv = dv * (amax*h/a); s->v = s->v + dv;
        Q4 e = mul(qt, {-s->q.x, -s->q.y, -s->q.z, s->q.w}); V3 dw = (s->w + rotv(e) * (h*wn*wn)) * den - s->w; float aw = amax / std::sqrt(s->k2) * 1.5f; a = len(dw); if (a > aw*h) dw = dw * (aw*h/a); s->w = s->w + dw;
        float sp = len(s->v), lim = .9f / h; if (sp > lim) s->v = s->v * (lim/sp);
        s->x = s->x + s->v * h; s->q = turn(s->q, s->w * h);
        s->cand(s->x); if (!s->act.empty() || s->pl) { M3 R = mat(s->q); s->near.clear(); for (size_t i = 0; i < s->r.size(); i++) { V3 p = R * s->r[i] + s->x; float d = s->dist(p, nullptr); if (s->pl) d = std::min(d, dot(s->pn, p) - s->pd); if (d + s->al[i] < .35f) s->near.push_back((int)i); }
            M3 R0 = mat(q0); if (!s->near.empty()) for (int it = 0; it < 8; it++) { bool any = false; for (int i : s->near) { V3 r = R * s->r[i], p = r + s->x; V3 n; float d = s->dist(p, &n); if (s->pl) { float e2 = dot(s->pn, p) - s->pd; if (e2 < d) { d = e2; n = s->pn; } } d += s->al[i]; if (d >= 0 || d < -50) continue; any = true;
                    V3 rn = cross(r, n); float wi = 1 + dot(rn, rn) / s->k2, l = std::min(-d, .8f) / wi; s->x = s->x + n * l; s->q = turn(s->q, rn * (l / s->k2)); load += l; if (z == ns-1 && it == 0) { s->touch++; tp = tp + p * l; tw += l; }
                    // friction: the touching point resists sliding
                    V3 p0 = R0 * s->r[i] + x0; r = mat(s->q) * s->r[i]; V3 dp = r + s->x - p0; dp = dp - n * dot(dp, n); float t = len(dp); if (t > 1e-6f) { V3 u = dp * (-1/t); V3 ru = cross(r, u); float wt = 1 + dot(ru, ru) / s->k2, m = std::min(t / wt, .22f * l); s->x = s->x + u * m; s->q = turn(s->q, ru * (m / s->k2)); }
                    if ((it & 1) == 0) R = mat(s->q); } R = mat(s->q); if (!any) break; } }
        s->v = (s->x - x0) * (1/h); s->w = rotv(mul(s->q, {-q0.x, -q0.y, -q0.z, q0.w})) * (1/h); }
    if (tw > 0) s->tp = tp * (1/tw); out[0] = s->x.x; out[1] = s->x.y; out[2] = s->x.z; out[3] = s->q.x; out[4] = s->q.y; out[5] = s->q.z; out[6] = s->q.w; return load / dt; }
int asm_run(AsmSim *s, const float *W, int n, float T, float err, float *out, float *ld, int cap) {
    if (n < 1 || cap < 1) return 0; std::vector<float> L(n, 0.f); for (int i = 1; i < n; i++) { V3 a{W[7*i-7], W[7*i-6], W[7*i-5]}, b{W[7*i], W[7*i+1], W[7*i+2]}; Q4 qa{W[7*i-4], W[7*i-3], W[7*i-2], W[7*i-1]}, qb{W[7*i+3], W[7*i+4], W[7*i+5], W[7*i+6]}; float an = len(rotv(mul(qb, {-qa.x, -qa.y, -qa.z, qa.w}))); L[i] = L[i-1] + std::max(len(b - a), an * std::min(60.f, s->rad)); }
    float tot = std::max(L[n-1], 1e-3f); int N = std::min(cap, (int)std::ceil((T + .25f) * 60) + 1); asm_pose(s, W); for (int k = 0; k < 7; k++) out[k] = W[k]; ld[0] = 0;
    for (int f = 1; f < N; f++) { float t = f / 60.f, u = std::min(1.f, t / T), e = u * u * (3 - 2 * u), d = e * tot; int i = 1; while (i < n-1 && L[i] < d) i++; if (n == 1) i = 0; float k = i ? std::min(1.f, std::max(0.f, (d - L[i-1]) / std::max(1e-4f, L[i] - L[i-1]))) : 0; const float *A = W + 7 * std::max(0, i-1), *B = W + 7 * i;
        V3 p{A[0]+(B[0]-A[0])*k, A[1]+(B[1]-A[1])*k, A[2]+(B[2]-A[2])*k}; Q4 qa{A[3], A[4], A[5], A[6]}, qb{B[3], B[4], B[5], B[6]}; Q4 q = turn(qa, rotv(mul(qb, {-qa.x, -qa.y, -qa.z, qa.w})) * k);
        float g = err * (1 - e) * (t < .3f ? t / .3f : 1), r = std::max(25.f, s->rad); V3 o{std::sin(6.1f*t+.4f), std::sin(4.7f*t+2.1f), std::sin(5.3f*t+4.f)}; p = p + o * g; q = turn(q, V3{std::sin(3.9f*t+1.f), std::sin(5.1f*t+.2f), std::sin(4.3f*t+3.f)} * (g * 1.4f / r));
        float tg[7] = {p.x, p.y, p.z, q.x, q.y, q.z, q.w}; bool last = t > T; ld[f] = asm_step(s, tg, 1/60.f, last ? 45.f : 38.f, last ? 60000.f : 30000.f, out + 7*f); }
    return N; }
int asm_touch(AsmSim *s, float *p) { p[0] = s->tp.x; p[1] = s->tp.y; p[2] = s->tp.z; return s->touch; }
}
