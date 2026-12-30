// Crash simulation: the airframe as ~150 rigid pieces held together by bonds that break when their load exceeds their strength.
// Extended position based dynamics (XPBD), 3000 steps per second, on its own thread; the result is recorded, so it can be replayed at any speed.
#pragma once
#include "world.hpp"
#include <thread>
#include <mutex>
#include <atomic>
namespace x40 {
struct V3 { double x = 0, y = 0, z = 0; V3() {} V3(double a, double b, double c) : x(a), y(b), z(c) {} V3 operator+(const V3 &o) const { return {x+o.x, y+o.y, z+o.z}; } V3 operator-(const V3 &o) const { return {x-o.x, y-o.y, z-o.z}; } V3 operator*(double k) const { return {x*k, y*k, z*k}; } V3 &operator+=(const V3 &o) { x += o.x; y += o.y; z += o.z; return *this; } V3 &operator-=(const V3 &o) { x -= o.x; y -= o.y; z -= o.z; return *this; } double dot(const V3 &o) const { return x*o.x+y*o.y+z*o.z; } V3 cross(const V3 &o) const { return {y*o.z-z*o.y, z*o.x-x*o.z, x*o.y-y*o.x}; } double len() const { return sqrt(dot(*this)); } };
struct Qt { double w = 1, x = 0, y = 0, z = 0; Qt() {} Qt(double a, double b, double c, double d) : w(a), x(b), y(c), z(d) {} Qt operator*(const Qt &o) const { return {w*o.w-x*o.x-y*o.y-z*o.z, w*o.x+x*o.w+y*o.z-z*o.y, w*o.y-x*o.z+y*o.w+z*o.x, w*o.z+x*o.y-y*o.x+z*o.w}; } Qt conj() const { return {w, -x, -y, -z}; } void norm() { double n = 1/sqrt(w*w+x*x+y*y+z*z); w *= n; x *= n; y *= n; z *= n; }
    V3 rot(const V3 &v) const { V3 u(x, y, z), t = u.cross(v)*2; return v+t*w+u.cross(t); } V3 inv(const V3 &v) const { return conj().rot(v); } void turn(const V3 &a) { Qt d(0, a.x*.5, a.y*.5, a.z*.5), r = d*(*this); w += r.w; x += r.x; y += r.y; z += r.z; norm(); } V3 vec() const { double s = w < 0 ? -2 : 2; return {x*s, y*s, z*s}; } };
enum BondKind { BkCrack = 0, BkGlue, BkMagnet, BkScrew, BkCarbon, BkWire, BkHinge, BkBlade, BkAxle };
struct BkPart { std::string id, name; int kind = 0, strct = 0; double g = 0; };                                  // kind 0 printed, 1 component
struct BkBody { int part = 0; double m = 1, im = 1, vol = 0, r = .01; V3 I, iI, c, d; bool hard = false, blade = false, wheel = false; std::vector<V3> p; std::vector<float> off;
    V3 x, v, w, x0; Qt q, q0; V3 cn; double cd = 1e3, crush = 0, peakG = 0, maxF = 0, acc = 0; bool snag = false, wet = false; int held = 0; };
struct BkBond { int a = 0, b = 0, kind = 0; V3 pa, pb, n; double Ft, Fs, Mb, Mt, ct, cr; bool broken = false, axle = false; Qt rest; double bend = 0; V3 lp, la; double D = 0; float tb = -1; };
struct Breakup {
    std::vector<BkPart> parts; std::vector<BkBody> body0, body; std::vector<BkBond> bond0, bond; int mainBody = 0; bool ok = false; int cut_side = 0; double cut_x = 0; /* structural failure: side (-1 left, 1 right, 0 random) and distance from the centre line (m) at which the printed wing gives way */ V3 cg; double strength = 1;
    bool load(const std::string &dir, const Aircraft &ac);
    /* pos E,N,up of the CG; q: aircraft axes (x right, y forward, z up) -> E,N,up; v, w in E,N,up */
    void start(const World *wd, int kind, double t, V3 pos, Qt q, V3 v, V3 w, const double rpm[2], double windE, double windN, uint32_t seed);
    void stop(); ~Breakup() { stop(); }
    bool active() const { return started; } bool finished() const { return done; } double t0 = 0; double length(); int pose(double t, float *out, int cap); int report(X40Damage *out, int cap); double energy() const;
    void runNow() { sim(); }                                                                                      // tests: without the thread
    static constexpr int NF = 11; bool threaded = true;
private:
    const World *wd = nullptr; int kind = 0; std::thread th; std::atomic<bool> quit{false}, done{false}, started{false}; std::mutex mx; std::vector<std::vector<float>> fr; std::vector<double> ft; double wE = 0, wN = 0, rpm0 = 0, tw = 0, v0 = 0, z0 = 0; unsigned long long rs = 1; V3 wirePt; int wireBody = -1; std::vector<std::pair<int, int>> pairs;
    double u() { rs ^= rs<<13; rs ^= rs>>7; rs ^= rs<<17; return ((rs>>11)+.5)*(1.0/9007199254740992.0); }
    void sim(); void step(double h); void record(double t); bool solid(const V3 &p, const V3 &v, V3 &n, double &pen) const;
};
}
