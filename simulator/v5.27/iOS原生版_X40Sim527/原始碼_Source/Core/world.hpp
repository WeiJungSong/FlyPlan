// Field package: terrain, surfaces, obstacles, power lines, start points and airspace.
#pragma once
#include "plant.hpp"
#include "x40core.h"
namespace x40 {
struct Raster { int n = 0; double x0 = 0, y0 = 0, dx = 1; std::vector<int16_t> v; double k = .01;                    // row 0 = south, value = v*k
    bool ok() const { return n > 1; } bool inside(double e, double nn) const { return e > x0 && nn > y0 && e < x0+dx*(n-1) && nn < y0+dx*(n-1); }
    double at(double e, double nn, double *ge = nullptr, double *gn = nullptr) const { double fx = clampd((e-x0)/dx, 0, n-1.001), fy = clampd((nn-y0)/dx, 0, n-1.001); int i = (int)fx, j = (int)fy; fx -= i; fy -= j; const int16_t *p = &v[(size_t)j*n+i]; double a = p[0], b = p[1], c = p[n], d = p[n+1]; if (ge) *ge = ((b-a)*(1-fy)+(d-c)*fy)*k/dx; if (gn) *gn = ((c-a)*(1-fx)+(d-b)*fx)*k/dx; return ((a*(1-fx)+b*fx)*(1-fy)+(c*(1-fx)+d*fx)*fy)*k; }
    double near(double e, double nn) const { int i = (int)clampd((e-x0)/dx+.5, 0, n-1), j = (int)clampd((nn-y0)/dx+.5, 0, n-1); return v[(size_t)j*n+i]*k; } };
struct Wire { std::vector<double> p; double r = .02; double lo[3], hi[3]; };                                                               // E,N,alt triples
struct Start { std::string name; double e, n, hdg; };
struct Zone { std::string name, rule; int kind; double limit; std::vector<float> p; double x0, y0, x1, y1; };
struct World : GroundFn {
    std::string id = "flat", name = "Test field"; double lat = 25.0, lon = 121.45, alt0 = 0; Raster near, far, top, deck, under; std::vector<uint8_t> surf, tmask; std::vector<Wire> wires; std::vector<Start> starts{{"0", 0, 0, 0}}; std::vector<Zone> zones;
    double rw_e = 0, rw_n = 0, rw_hdg = 0, rw_len = 0, rw_wid = 0, rw_mu = .05, rw_rough = .004; int rw_mat = 0; bool flat = true; double pilot_e = 0, pilot_n = 0;
    Ground at(double N, double E) const override; double ground(double E, double N) const; int surface(double E, double N) const; double topAt(double E, double N) const;
    int hit(double E, double N, double alt, double r) const;                                                          // X40_CRASH_* of an obstacle at this point
    bool load(const std::string &dir, std::string &err);
    void airspace(double E, double N, double agl, int &lvl, int &zone, int &reason, double &dist, double &limit) const;
};
}
