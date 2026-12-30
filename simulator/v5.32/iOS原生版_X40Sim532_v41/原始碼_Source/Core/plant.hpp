// 6-DoF flight model: strip aerodynamics with dynamic stall, propulsion, gear and ground contact.
#pragma once
#include "aircraft.hpp"
namespace x40 {
struct State { double x[3] = {0,0,0}, vb[3] = {0,0,0}, w[3] = {0,0,0}, q[4] = {1,0,0,0}, thr[2] = {0,0}; };       // NED position (m), body velocity, body rates, attitude, motor state 0..1
struct Input { double dL = 0, dR = 0, dL2 = 0, dR2 = 0, dr = 0, steer = 0, thc[2] = {0,0}, gb[3] = {0,0,0}, pg = 0, windN = 0, windE = 0, windD = 0; };
struct AeroOut { double alpha = 0, beta = 0, V = 1, CL = 0, CD = 0, Cl = 0, Cm = 0, Cn = 0, CY = 0, gmax = 0, gL = 0, gR = 0, nstall = 0; };
struct Ground { double h = 0, nN = 0, nE = 0; int mat = 0; double mu_roll = -1, rough = .004; bool water = false; };           // height, slope dh/dN dh/dE, surface
struct GroundFn { virtual ~GroundFn() {} virtual Ground at(double N, double E) const { return Ground(); } };
void quat_dcm(const double q[4], double C[3][3]); void dcm_euler(double C[3][3], double &f, double &t, double &y); void euler_quat(double f, double t, double y, double q[4]);
struct Plant {
    const Aircraft *ac = nullptr; const GroundFn *gnd = nullptr; double rho = 1.20, soc = 1, clmax_k = 1, CD0_add = 0, dCm_add = 0, asym_add = 0, kT_mot[2] = {1,1}, broken_wing[2] = {0,0}; bool shear = true; double z0 = .03;
    double gs[64] = {0}; AeroOut ao; double cpF[24] = {0}; int cp_mat[24] = {0}; double Tsum = 0, T[2] = {0,0}; bool contact = true, gear_ok[3] = {true,true,true}; double extra_brake = 0, anc[24] = {0}; double wset[2] = {0,0}, steer_e = 0, e_def[4] = {0,0,0,0}, nzv = 1; double sfx[64] = {0}, sfz[64] = {0}, smc[64] = {0}, wF[3][3] = {{0}};     // permanent travel of the main wheels (m), turn of the nose wheel against its rod (rad); air load of every strip (body axes N, N m), load of the wheels nose, left, right in body axes: for the strength monitor
    bool stick = false;       // stick: static tyre friction when (almost) standing still
    void reset() { for (double &g : gs) g = 0; ao = AeroOut(); for (double &f : cpF) f = 0; for (double &f : anc) f = 0; gear_ok[0] = gear_ok[1] = gear_ok[2] = true; wset[0] = wset[1] = steer_e = 0; for (int i = 0; i < 64; i++) sfx[i] = sfz[i] = smc[i] = 0; for (auto &q : wF) for (double &f : q) f = 0; kT_mot[0] = kT_mot[1] = 1; broken_wing[0] = broken_wing[1] = 0; }
    void aero(double dt, const double vb[3], const double w[3], double pg, const Input &u, double h, double F[3], double M[3], AeroOut &o);
    double Ttab(double V) const; double thrust1(double d, double Vax) const;
    void deriv(const State &s, const Input &u, double dt, State &d, double *nz, double acc[3]);
};
}
