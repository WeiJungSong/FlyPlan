// Aircraft package: everything the flight model needs to know about one airframe (loaded from aircraft.json).
#pragma once
#include <string>
#include <vector>
#include <map>
#include "json.hpp"
namespace x40 {
inline double clampd(double x, double a, double b) { return x < a ? a : (x > b ? b : x); }
constexpr double PI = 3.14159265358979323846, D2R = PI / 180.0, R2D = 180.0 / PI, G0 = 9.80665;
double itp(const std::vector<double> &xs, const std::vector<double> &ys, double x);
enum ContactKind { NoseWheel = 0, MainWheel = 1, Skid = 2, WingTip = 3, PropDisc = 4, Body = 5 };
struct Contact { double x, y, z; int kind; double k, c; std::string name; double f1 = 0, f2 = 0; std::string part; };        // SCAD mm (x right, y forward, z up); f1: force of the first crack in the printed shell, f2: the shell gives way, N (0: not used)
struct Motor { double x, y, z, tilt; int pwm; int spin; };                          // mm, deg, servo output 1..16
struct Surface { int pwm; std::string role; double up, dn, trim; };                  // role: inL inR outL outR rudder steer
double gear_load(const struct Aircraft &a, double pen, bool nose);                     // static load of one leg at a given penetration
/* main leg with a wire that can bend for good: set = permanent wheel travel so far (m), f/add: hysteresis factor and damping force that the wire also feels; returns the load and moves set along */
double gear_load_set(const struct Aircraft &a, double pen, double f, double add, double &set);
struct Aircraft {
    std::string id, name, version, dir, param_file; std::map<std::string, double> fc_over;
    // mass and inertia about the CG, SI; CG in SCAD mm
    double m = 1.84, Ixx = .0722, Iyy = .1438, Izz = .2116, Ixz = .0033, cgx = 0, cgy = -1.5, cgz = 10.6;
    // aerodynamics: nw wing strips + nf fins, influence matrices (row = strip, column = local normal wash)
    int nw = 0, nf = 0, nt = 0; double Sref = .527, b = 1.216, c = .528, finS = .0343375, finX = -.316, finZ = .100, finY = .330, finCant = 8, finC = .167, rollW = .47662;
    std::vector<double> Kcn, Kcm, K0cn, K0cm, KLcn, KLcm, KRcn, KRcm, KL2cn, KL2cm, KR2cn, KR2cm, Krcn, Krcm, Kqcn, Kqcm, Gy, GS, Gc, Gle, Gsw, Gtw, Gel, Gel2;
    std::vector<double> RA; std::map<std::string, std::vector<double>> R, DB;
    double kCLa = 1, kCnb = 1, kClb = 1, kCnr = 1, kClp = 1, kCmq = 1, kCnda = 1, dCnda = 0, eta_e = 1, eta_a = 1, eta_r = .9, dCm0 = 0, dNP = 0, clmax = .80, clmo = .15, asym = 0, CD0 = .0245, kInd = .20, TF = 4, blank = .6, khi = .7, dlin = 12;
    double hm0 = .060, hma = -.0036, hmd = -.0128, hmc = .065, hmb = .129, hmbo = 0;               // elevon hinge moment; hmbo: span of the outer surface (0: same as the inner one)
    // propulsion
    std::vector<Motor> motors; double thr_k = .83, kT = 1, mot_tau = .08, windmill = .0069, thr_ref = .91, kQ = .0125; std::vector<double> T10, T05, T02; double Tv = 2; double prop_d = .1778; double poles = 14, kv = 1400; double kRev = 0, rev_dead = .35;      // kRev > 0: speed controllers in 3D mode, reverse thrust / forward thrust; pause when the direction changes
    std::vector<double> Ed, Ev, Es, EI, EU, ER;
    double cap = 4.8, soc_arm = 1; int cells = 4;
    // servos and linkage
    double srv_rate = 265, srv_tau = .015, srv_delay = .015, srv_frame = .02, srv_lash = .3, srv_mix = 2.25, srv_torque = 2.0, rud_rate = 500, RUD = 30, steer_max = 20;
    std::vector<Surface> surf;
    // landing gear and contacts
    std::vector<Contact> contacts; double att_static = 1.5, nose_y = 500, tip_x = 600, tip_y = -270, mu_roll = .05, mu_lat = .65, gear_max = 130, gear_base = 233, wheel_z = -130;
    double wheel_r = 32.5; double k_wire = 0, k_strut = 0, f_strut = 0, s_strut = .018, k_leg = 29000, k_foam = 3800, k_foam2 = 60000, x_foam = .015, x_foamn = .012, h_main = 0, h_nose = 0, lim_main = 205, lim_nose = 170;   // wheel foam in series with the main wire / the sprung nose leg; hysteresis; load at which a leg stays bent
    double k_steer = 0, t_steer = .28;                                                               // v5.28: elastic steering rod: N m per rad, largest torque (0: stiff)
    std::vector<double> wire_F, wire_set; double wire_max = 0;                                       // v5.32: main wire 4.0 mm: load on one wheel (N) -> permanent wheel travel (mm); wire_max: load at which the leg folds (0: elastic only)
    int rud_split = 0, rud_l_pwm = 9;                                                                               // v5.28: one servo for each rudder
    double warm_T0 = 25, warm_k = 0;                                                                 // strength of the foamed PLA: loss per degree above T0
    // sensors
    double aspd_tau = .25, aspd_noise = .25; std::vector<double> imu{0, 0, 0}; double rng_max = 0, rng_h = .093; std::vector<double> rng_pos{0, 128, -45};      // height sensor (0: none): range m, height of the lens above the ground on the wheels, position mm
    int radio = 522; double thr_hi = 1;                                                           // transmitter model; upper half of the throttle channel
    // cameras (SCAD mm, deg)
    double cam[3] = {0, 505, 30}, cam_pitch = 0, cam_fov = 117;
    Json raw;
    bool load(const std::string &dir, std::string &err);
};
}
