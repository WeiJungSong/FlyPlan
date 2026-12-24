// Simulation loop: transmitter logic, weather, actuators, battery, sensors, damage, airspace; runs inside the firmware's 500 Hz step.
#include "world.hpp"
#include "breakup.hpp"
#include "x40_fc.h"
#include <atomic>
#include <mutex>
#include <condition_variable>
#include <thread>
#include <pthread.h>
#include <cstring>
#include <algorithm>
#include <chrono>
#include <functional>
#include <unistd.h>
#include <sys/stat.h>
using namespace x40;
typedef std::chrono::steady_clock Clk;
static double wall() { return std::chrono::duration<double>(Clk::now().time_since_epoch()).count(); }
struct Rng { unsigned long long s; void seed(double v) { s = 88172645463325252ULL^(unsigned long long)(v*2654435761.0); for (int i = 0; i < 20; i++) u(); } double u() { s ^= s<<13; s ^= s>>7; s ^= s<<17; return ((s>>11)+0.5)*(1.0/9007199254740992.0); } double g() { return sqrt(-2*log(u()))*cos(2*M_PI*u()); } };
struct Ev { double t; int ch; double v, ramp; };
struct X40Core {
    Aircraft ac; World wd; Breakup bk; Plant pl; State s; Input u; Rng rng, rng2; bool loaded = false; std::string workdir, params; X40FcCfg cfg{};
    static constexpr double dt = 0.002; long k = 0; double t = 0, t_ready = 45;
    // shared with the app
    std::mutex mx; std::condition_variable cv; X40Radio radio{}; X40Weather wx{0, 0, .14f, .15f, 0, 25, 1013, 1, 1}; std::atomic<bool> paused{false}, running{false}, quit{false}; std::atomic<double> rate{1}; bool realtime = true; int want_reset = -1; World *wnext = nullptr; float want_soc = -1; struct { int on; double v, t; } fail[X40_FAIL_COUNT] = {};
    double w0 = 0, t0 = 0, settle = 0; int navN = 0; bool ready = false; bool canArm() { X40FcState f; x40fc_get(&f); return f.nav_resets > navN && f.can_arm; }
    static constexpr int NS = 128; X40Snap ring[NS]; long ns = 0; FILE *rec = nullptr;
    static constexpr long NH = 15000; std::vector<X40Snap> hist; long nh = 0; bool hfreeze = false;                 // flight recorder: the last 120 s at 125 Hz, stops at the crash
    int fmode = -1, farmed = 0; char fname[12] = ""; double rngv = -1;                                              // flight mode for the recorder; height sensor
    struct { bool on = false, req = false; double want[4] = {0,0,0,0}, e[4] = {0,0,0,0}, x2 = 0, yaw0 = 0; } bench;                  // aircraft on the work bench or in the hands of the pilot: roll, pitch, yaw (deg), lift (m)
    double tz[2] = {-9, -9}; int lg[2] = {0, 0};                                                                        // 3D speed controllers: pause at reversal
    int nlow = 0; double t15 = 0, t8 = 1; bool l17 = false, braking = false;                                            // brake logic of the v5.27 transmitter
    // actuators
    double smin[17], smax[17], strm[17]; bool srev[17]; double cm[4], q[4][8], sv[4], p[4], qd[8], cmd = 0, sd = 0, cms = 0, ss = 0; int own[4] = {1, 2, 7, 8};
    // sensors, battery, weather
    double asf = 0, aspd10 = 0, frz = -1, ug = 0, v1 = 0, v2 = 0, w1 = 0, w2 = 0, pg = 0, Vb = 16.7, Ib = .9, mAh = 0, rpm[2] = {0,0}, wo[3] = {0,0,0}, acc[3] = {0,0,-G0}, nz = 1, gs1 = 0, gs2 = 0, dg = 0, wk_def = 0, wk_sig = 0, wUp = 0, wt[3] = {0,0,0}, sigNow = 0; struct Th { double e, n, r, w; } th[6]; double thN = 0, thE = 0;
    // damage
    int crash = 0, crash_part = -1; double crash_v = 0; bool broken = false, inwater = false; double tip_t = 0;
    // radio
    double rcp[17]; float rq[16][4]; int ri = 0; double lo = 0, hi = 0; int fst = 1; double hd[64]; int hn = 0; bool link = true; double lq = 100, rssi = -40; bool armed_sw = false; int rc_delay = 5; double scT = 0, scD = 0;
    double home[3] = {0,0,0}; int start = 0; double trav[3] = {0,0,0}, wspd = 0; int asl = 0, asz = -1, asr = 0; double asd = 1e9, aslim = 122; double cpu = 0;
    // scripted runs (verification): same event format as the SITL battery
    std::vector<Ev> ev; bool script = false; std::map<std::string, double> Q; std::function<void(X40Core &, double, double *)> pilot; std::function<void(X40Core &, double)> hook; double stk[4] = {0,0,0,0}, s0[4] = {0}, sT[4] = {0}, tS[4] = {0}, rp[4] = {0}; double T0 = 60; double sigw_fix = -1, windN_fix = 0, windE_fix = 0;

    void loadServo(const std::string &file) {
        for (int i = 0; i < 17; i++) { smin[i] = 1100; smax[i] = 1900; strm[i] = 1500; srev[i] = false; }
        FILE *f = fopen(file.c_str(), "r"); if (!f) return; char ln[256]; while (fgets(ln, 256, f)) { char a[64]; double v; if (ln[0] == '#') continue; for (char *c = ln; *c; c++) if (*c == ',') *c = ' '; if (sscanf(ln, "%63s %lf", a, &v) != 2 || strncmp(a, "SERVO", 5)) continue; int c = atoi(a+5); char *us = strchr(a, '_'); if (c < 1 || c > 16 || !us) continue; if (!strcmp(us, "_MIN")) smin[c] = v; else if (!strcmp(us, "_MAX")) smax[c] = v; else if (!strcmp(us, "_TRIM")) strm[c] = v; else if (!strcmp(us, "_REVERSED")) srev[c] = v > 0; } fclose(f); }
    double sc(int ch, double pwm) const { double a = smin[ch], b = smax[ch], c = strm[ch]; if (srev[ch]) pwm = a+b-pwm; pwm = clampd(pwm, a, b); return pwm > c ? 4500*(pwm-c)/(b-c) : 4500*(pwm-c)/(c-a); }
    double e3(const std::vector<double> &T, double d, double v, double x) const { const auto &D = ac.Ed, &V = ac.Ev, &S = ac.Es; size_t i = 0, j = 0, kk = 0, nv = V.size(), ns_ = S.size(); d = clampd(d, D.front(), D.back()); v = clampd(v, V.front(), V.back()); x = clampd(x, S.front(), S.back()); while (i < D.size()-2 && d > D[i+1]) i++; while (j < nv-2 && v > V[j+1]) j++; while (kk < ns_-2 && x > S[kk+1]) kk++; double a = (d-D[i])/(D[i+1]-D[i]), b = (v-V[j])/(V[j+1]-V[j]), c = (x-S[kk])/(S[kk+1]-S[kk]), r = 0; for (int m = 0; m < 8; m++) { size_t I = i+(m&1), J = j+((m>>1)&1), K = kk+(m>>2); r += T[(I*nv+J)*ns_+K]*((m&1) ? a : 1-a)*(((m>>1)&1) ? b : 1-b)*((m>>2) ? c : 1-c); } return r; }
    void place(int si) {
        bk.stop(); { std::lock_guard<std::mutex> hl(hmx); nh = 0; hfreeze = false; } tz[0] = tz[1] = -9; lg[0] = lg[1] = 0; nlow = 0; t15 = 0; t8 = 1; l17 = braking = false; start = std::max(0, std::min(si, (int)wd.starts.size()-1)); const Start &st = wd.starts[start]; double psi = st.hdg*D2R, thd = ac.att_static*D2R; s = State(); euler_quat(0, thd, psi, s.q); s.x[0] = st.n; s.x[1] = st.e;
        double g = wd.ground(st.e, st.n); double cz = ac.wheel_z, cy = -46; for (auto &c : ac.contacts) if (c.kind == MainWheel) { cy = c.y; cz = c.z; }
        s.x[2] = -g-((-cz+ac.cgz)*.001*cos(thd)+(-cy+ac.cgy)*.001*sin(thd)-0.0005); pl.reset(); pl.soc = pl.soc <= 0 ? 1 : pl.soc; u = Input(); double d0 = ac.surf[0].trim;
        for (int i = 0; i < 4; i++) { cm[i] = sv[i] = p[i] = d0; for (double &x : q[i]) x = d0; } for (double &x : qd) x = 0; cmd = sd = cms = ss = 0; asf = aspd10 = 0; ug = v1 = v2 = w1 = w2 = pg = 0; crash = 0; crash_part = -1; crash_v = 0; broken = inwater = false; tip_t = 0; for (double &x : wo) x = 0; nz = 1; double C[3][3]; quat_dcm(s.q, C); for (int i = 0; i < 3; i++) acc[i] = -C[2][i]*G0; hn = 0; fst = 1; lo = hi = 0; }
    /* EdgeTX model of v5.22: mixes, sticky arm switch, fence logic (L03..L09) */
    void transmitter(const X40Radio &r, const X40FcState &fs) {
        bool man = r.sd_manual, can = r.sa_arm && r.sb_mode == 0 && !man; if (can) armed_sw = true; if (!r.sa_arm) armed_sw = false; double wt_ = man ? .5 : 1;
        double h = -s.x[2]+0-wd.ground(s.x[1], s.x[0])-hubh(); hd[hn%64] = script ? h : fs.alt_rel; double ht = hn >= 25 ? hd[(hn-25)%64] : hd[hn%64]; hn++; bool L = ht < 8 && r.throttle < .25, H = ht > 12 || r.throttle > .35; lo = L ? lo+.02 : 0; hi = H ? hi+.02 : 0; if (fst && lo > 1) fst = 0; if (!fst && hi > 1.0) fst = 1;
        bool gpsbad = !script && ready && fs.gps_sats < 6;
        rcp[1] = 1500+512*clampd(r.roll*wt_, -1, 1); rcp[2] = 1500+512*clampd(r.pitch, -1, 1); rcp[3] = 988+1024*clampd(r.throttle, 0, 1); rcp[4] = 1500+512*clampd(r.yaw*wt_, -1, 1);
        rcp[5] = armed_sw ? 2012 : 988; scT = r.sc_auto == 1 ? scT+.02 : 0; scD = r.sc_auto == 2 ? scD+.02 : 0; rcp[6] = r.sc_auto == 2 || scT > .6 ? 2012 : 988; /* CH6 (RTL) comes 0.6 s after SC reaches the middle and stays on in the AUTOLAND position: if it went low when AUTOLAND starts, ArduPlane would fall back to the mode switch (the first v5.22 radio setup did that) */  rcp[7] = fst && !gpsbad && (ac.radio >= 527 || !r.se_fence_off) ? 2012 : 988; rcp[8] = ac.radio < 527 && r.s1_knob < 0 ? 2012 : 988; rcp[9] = r.s1_knob > 0 ? 1500 : 1000; rcp[10] = man ? 2012 : 988; rcp[11] = scD > .5 ? 2012 : 988; /* CH11 (AUTOLAND) 0.5 s after CH6, so that the order in which the receiver delivers the auxiliary channels does not matter (radio setup 2026-12-23, L12..L14) */ rcp[12] = r.sb_mode == 0 ? 1100 : r.sb_mode == 1 ? 1425 : 1900; for (int i = 13; i < 17; i++) rcp[i] = 1500;
        /* v5.27: upper half of CH3 limited; SE held = reverse thrust.  L09 height < 3 m, L16 throttle stick closed, L19 = GV8: height sensor 0.02..0.30 m in two telemetry frames in a row */
        if (ac.thr_hi < 1 && rcp[3] > 1500) rcp[3] = 1500+(rcp[3]-1500)*ac.thr_hi;
        if (ac.radio >= 527) { if (hn%10 == 0) nlow = rngv >= .02 && rngv <= .30 ? nlow+1 : 0; bool L15 = r.se_brake && ht < 3 && r.throttle < .05 && nlow >= 2; if (L15 && r.sc_auto != 0) l17 = true; if (r.sc_auto == 0) l17 = false; bool L18 = L15 || l17; t15 = L15 ? t15+.02 : 0; t8 = L15 ? 0 : t8+.02; braking = L15;
            if (t15 > .5) rcp[3] = 1500; if (t8 < .5) rcp[8] = 2012; if (L18) rcp[6] = rcp[10] = rcp[11] = rcp[12] = 988; } }
    double hubh() const { return (-ac.wheel_z+ac.cgz)*.001; }
    /* wakes of whatever stands upwind (embankment, trees, buildings), slope wind, thermals: engineering estimates, off in verification runs.  Horizontal gusts near the ground are 2 sigma_w (Dryden, MIL-F-8785C): 0.28 U in the open, at most 0.41 U close behind an obstacle (measured: up to 2.5 times the 1.9 u* of flat land in the lee of a hill, doi 10.1007/BF00120605; vertical gusts hardly change) */
    void terrainWind(double E, double N, double alt, double U, double dirTo) {
        wk_def = wk_sig = 0; wUp = 0; if (wd.flat || wx.terrain_wake <= 0 || U < .3) return; double ce = sin(dirTo), cn = cos(dirTo); static const double D[] = {6, 12, 20, 32, 48, 70, 100, 140, 190, 250}; double g0 = wd.ground(E, N);
        for (double d : D) { double tp = wd.topAt(E-ce*d, N-cn*d), H = tp-std::min(g0, wd.ground(E-ce*(d+40), N-cn*(d+40))); if (H < 1.5) continue; double z = (alt-g0)/H; if (z > 1.8) continue; double f = sm01((1.8-z)/1.1), k1 = exp(-d/(9*H)); wk_def = std::max(wk_def, .55*f*k1); wk_sig = std::max(wk_sig, .15*f*exp(-d/(13*H))); }
        double s60 = 40, ge = (wd.ground(E+s60, N)-wd.ground(E-s60, N))/(2*s60), gn = (wd.ground(E, N+s60)-wd.ground(E, N-s60))/(2*s60); wUp = clampd(U*(ge*ce+gn*cn), -4, 4)*exp(-std::max(0.0, alt-g0)/70); wk_def *= wx.terrain_wake; wk_sig *= wx.terrain_wake; wUp *= wx.terrain_wake; }
    static double sm01(double x) { x = clampd(x, 0, 1); return x*x*(3-2*x); }
    void shatter(int kind) { if (script || !bk.ok) return; double C[3][3]; quat_dcm(s.q, C); auto ned = [&](double x, double y, double z) { return V3(C[1][0]*x+C[1][1]*y+C[1][2]*z, C[0][0]*x+C[0][1]*y+C[0][2]*z, -(C[2][0]*x+C[2][1]*y+C[2][2]*z)); }; V3 X = ned(0, 1, 0), Y = ned(1, 0, 0), Z = ned(0, 0, -1); double tr = X.x+Y.y+Z.z; Qt q; if (tr > 0) { double S = sqrt(tr+1)*2; q = Qt(S/4, (Y.z-Z.y)/S, (Z.x-X.z)/S, (X.y-Y.x)/S); } else if (X.x > Y.y && X.x > Z.z) { double S = sqrt(1+X.x-Y.y-Z.z)*2; q = Qt((Y.z-Z.y)/S, S/4, (Y.x+X.y)/S, (Z.x+X.z)/S); } else if (Y.y > Z.z) { double S = sqrt(1+Y.y-X.x-Z.z)*2; q = Qt((Z.x-X.z)/S, (Y.x+X.y)/S, S/4, (Z.y+Y.z)/S); } else { double S = sqrt(1+Z.z-X.x-Y.y)*2; q = Qt((X.y-Y.x)/S, (Z.x+X.z)/S, (Z.y+Y.z)/S, S/4); } q.norm();
        bk.start(&wd, kind, t, V3(s.x[1], s.x[0], -s.x[2]), q, ned(s.vb[0], s.vb[1], s.vb[2]), ned(s.w[0], s.w[1], s.w[2]), rpm, u.windE, u.windN, (uint32_t)(k+7)); }
    void crashNow(int kind, int part, double v) { if (crash) return; shatter(kind); crash = kind; crash_part = part; crash_v = v; broken = v > 4.5 || kind == X40_CRASH_BUILDING || kind == X40_CRASH_BRIDGE; pl.kT_mot[0] = pl.kT_mot[1] = 0; if (kind == X40_CRASH_WATER) inwater = true; if (broken) { pl.broken_wing[0] = rng2.u() > .4 ? .8 : 0; pl.broken_wing[1] = rng2.u() > .4 ? .8 : 0; } }
    void step(const uint16_t pw[16], X40FcIn *in);
    void publish(); void trace(const uint16_t *pw); void rangefinder(); void benchStep(); std::mutex hmx;
    static void cb(void *c, const uint16_t p[16], X40FcIn *in) { ((X40Core *)c)->step(p, in); }
};
void X40Core::step(const uint16_t pw[16], X40FcIn *in) {
    // ---- pacing against the wall clock (the flight controller boots as fast as the CPU allows)
    if (realtime) { std::unique_lock<std::mutex> lk(mx); if (!ready && (t >= t_ready || (settle && t > settle+4 && canArm()))) { settle = 0; ready = true; w0 = wall(); t0 = t; } if (ready) { for (;;) { if (quit) break; if (paused) { cv.wait(lk); w0 = wall(); t0 = t; continue; } double due = w0+(t-t0)/rate, now = wall(); if (due-now > .0015) { lk.unlock(); std::this_thread::sleep_for(std::chrono::duration<double>(std::min(due-now, .004))); lk.lock(); continue; } if (now-due > .12) { w0 = now; t0 = t; } break; } } }
    double c0t = wall(); X40Radio r; X40Weather w; { std::lock_guard<std::mutex> l(mx); r = radio; w = wx; if (wnext) { bk.stop(); wd = std::move(*wnext); delete wnext; wnext = nullptr; place(std::max(0, want_reset)); for (int i = 0; i < 3; i++) home[i] = s.x[i]; x40fc_set_origin(wd.lat+home[0]/111132.95, wd.lon+home[1]/(111319.49*cos(wd.lat*D2R)), wd.flat ? 10 : -home[2], wd.starts[start].hdg); cv.notify_all(); } if (bench.req != bench.on) { double so = pl.soc; place(start); pl.soc = so; bench.on = bench.req; double C_[3][3], f_, t_, y_; quat_dcm(s.q, C_); dcm_euler(C_, f_, t_, y_); bench.yaw0 = y_; bench.x2 = s.x[2]; for (double &x : bench.e) x = 0; bench.e[1] = t_*R2D; }
        if (want_reset >= 0) { bench.on = bench.req = false; double so = pl.soc; place(want_reset); pl.soc = so; want_reset = -1; armed_sw = false; radio.sa_arm = 0; r.sa_arm = 0; { X40FcState f; x40fc_get(&f); navN = f.nav_resets; } x40fc_reset_nav(); if (realtime) { ready = false; settle = t; t_ready = t+60; } } if (want_soc >= 0) { pl.soc = want_soc; mAh = (1-want_soc)*ac.cap*1000; want_soc = -1; } }
    t = k*dt; double ts = t-T0; double C[3][3]; quat_dcm(s.q, C); double ph, th_, ps; dcm_euler(C, ph, th_, ps); double E = s.x[1], N = s.x[0], alt = -s.x[2], g0 = wd.ground(E, N), h = alt-g0, hagl = h-hubh();
    if (hook) hook(*this, t);
    if (script) { for (auto &e : ev) if (fabs(e.t-ts) < .5*dt) { if (e.ch <= 3) { s0[e.ch] = stk[e.ch]; sT[e.ch] = e.v; tS[e.ch] = ts; rp[e.ch] = e.ramp; } else if (e.ch > 100 && e.ch < 117) rcp[e.ch-100] = e.v; else if (e.ch == 5) pl.soc = e.v; } for (int i = 0; i < 4; i++) stk[i] = (rp[i] > 0 && ts < tS[i]+rp[i]) ? s0[i]+(sT[i]-s0[i])*(ts-tS[i])/rp[i] : sT[i]; }
    // ---- servo commands: PWM -> surface angle through the linkage
    if (pw[0] > 0) { for (int i = 0; i < 4; i++) { int ch = ac.surf[i].pwm; double o = sc(ch, pw[ch-1]), d0 = ac.surf[i].trim; cm[i] = o > 0 ? d0-(ac.surf[i].up+d0)*o/4500 : d0+(ac.surf[i].dn-d0)*(-o)/4500; } cmd = -ac.RUD*sc(ac.surf[4].pwm, pw[ac.surf[4].pwm-1])/4500; cms = ac.steer_max*(pw[ac.surf[5].pwm-1]-1500.0)/200; }
    for (int i = 0; i < 2; i++) { int ch = ac.motors[i].pwm; if (ac.kRev > 0) { double pp = pw[ch-1], v = pp < 900 ? 0 : pp >= strm[ch] ? (pp-strm[ch])/(smax[ch]-strm[ch]) : -(strm[ch]-pp)/(strm[ch]-smin[ch]); v = clampd(v, -1, 1); int g = v > .004 ? 1 : v < -.004 ? -1 : 0; if (g && lg[i] && g != lg[i] && tz[i] < 0) tz[i] = t; if (tz[i] >= 0) { if (t-tz[i] >= ac.rev_dead) { lg[i] = g ? g : lg[i]; tz[i] = -9; } else v = 0; } else if (g) lg[i] = g; u.thc[i] = v; }
        else u.thc[i] = clampd((pw[ch-1]-smin[ch])/(smax[ch]-smin[ch]), 0, 1); if (fail[X40_FAIL_MOTOR_L+i].on || crash) u.thc[i] = 0; }
    // ---- atmosphere
    double Va = std::max(pl.ao.V, 4.0); u.gb[0] = u.gb[1] = u.gb[2] = 0; u.pg = 0; u.windD = 0; bool live = t >= (script ? (Q.count("Tarm") ? Q["Tarm"] : 42)-.5 : 30); double sig; pl.rho = script ? 1.20 : w.pressure_hpa*100/(287.05*(w.temp_c+273.15))*exp(-alt/8400);
    if (script) { u.windN = windN_fix; u.windE = windE_fix; sig = sigw_fix; }
    else { double U = w.wind_speed, a1 = dt/18, a2 = dt/45; gs1 += -a1*gs1+sqrt(2*a1)*rng2.g(); gs2 += -a2*gs2+sqrt(2*a2)*rng2.g(); dg += -a2*dg+sqrt(2*a2)*rng2.g(); double Un = std::max(0.0, U*(1+w.gust*(.7*gs1+.7*gs2))), to = (w.wind_dir+180)*D2R+w.gust*.9*dg*(U > .5); if (k%10 == 0) terrainWind(E, N, alt, Un, to); Un *= 1-wk_def; u.windN = Un*cos(to); u.windE = Un*sin(to); u.windD = -wUp; sig = sqrt(w.turbulence*w.turbulence+wk_sig*wk_sig)*U+.12*w.thermal; }
    sigNow = sig;
    if (sig > 0 && live) { double hh = clampd(h, 3, 300), hf = hh/.3048, su = sig/pow(.177+.000823*hf, .4), Lw = hh, Lu = hf/pow(.177+.000823*hf, 1.2)*.3048, q1 = 1/sqrt(dt), Tu = Lu/Va, Tw = Lw/Va, n1 = rng.g()*q1, n2 = rng.g()*q1, n3 = rng.g()*q1, n4 = rng.g()*q1; ug += dt*(-ug+su*sqrt(2*Tu)*n1)/Tu; v1 += dt*(-v1+su*sqrt(Tu)*n2)/Tu; double dv = (-v2+v1)/Tu; v2 += dt*dv; w1 += dt*(-w1+sig*sqrt(Tw)*n3)/Tw; double dw = (-w2+w1)/Tw; w2 += dt*dw; double b = 1.216, sgp = sig*sqrt(.8*pow(M_PI*Lw/(4*b), 1./3)/Lw*M_PI*M_PI/(8*b)), Tp = 4*b/(M_PI*Va); pg += dt*(-pg+sgp*sqrt(2*Tp)*n4)/Tp; double kg = clampd(h/3, 0.15, 1); u.gb[0] = ug; u.gb[1] = v2+sqrt(3.)*Tu*dv; u.gb[2] = (w2+sqrt(3.)*Tw*dw)*kg; u.pg = pg*kg; }
    if (!script && w.thermal > 0) { double U = w.wind_speed, to = (w.wind_dir+180)*D2R; thE += U*sin(to)*dt; thN += U*cos(to)*dt; double wz = 0; for (auto &q_ : th) { double de = E-(q_.e+thE), dn = N-(q_.n+thN); de -= 900*floor(de/900+.5); dn -= 900*floor(dn/900+.5); double rr = hypot(de, dn)/q_.r; wz += q_.w*exp(-rr*rr)*(1-rr*rr); } u.windD -= w.thermal*wz*clampd(h/25, 0, 1); }
    // ---- battery and motors
    { double v = pl.ao.V, da = .5*(fabs(s.thr[0])+fabs(s.thr[1])), il = e3(ac.EI, fabs(s.thr[0]), v, pl.soc), ir = e3(ac.EI, fabs(s.thr[1]), v, pl.soc); Ib = .5*(il+ir); Vb = e3(ac.EU, da, v, pl.soc); if (fail[X40_FAIL_BATTERY].on) Vb -= fail[X40_FAIL_BATTERY].v; mAh += Ib*dt/3.6; pl.soc -= Ib*dt/3600/ac.cap; if (pl.soc < 0) pl.soc = 0; for (int i = 0; i < 2; i++) rpm[i] = s.thr[i] > .03 ? e3(ac.ER, s.thr[i], v, pl.soc) : s.thr[i] < -.03 ? -e3(ac.ER, -s.thr[i], 0, pl.soc) : 0; if (Vb < 9.5) u.thc[0] = u.thc[1] = 0; }
    // ---- pitot tube (10 Hz output)
    asf += dt/ac.aspd_tau*(pl.ao.V*std::max(cos(pl.ao.alpha*D2R)*cos(pl.ao.beta*D2R), 0.0)-asf);
    if (k%10 == 0) { if (script) { if (pilot) pilot(*this, ts, stk); } else { X40FcState fs; x40fc_get(&fs); fmode = fs.mode; farmed = fs.armed; strncpy(fname, fs.mode_name, 11); fname[11] = 0; X40Radio rr = r; transmitter(rr, fs); double d3 = sqrt(pow(E-wd.pilot_e, 2)+pow(N-wd.pilot_n, 2)+pow(alt-wd.ground(wd.pilot_e, wd.pilot_n)-1.4, 2)); rssi = -30-20*log10(std::max(d3, 1.0))-6*fabs(sin(ph))-3*rng2.u(); lq = clampd(100+(rssi+100)*4, 0, 100); } }
    if (k%50 == 0) { double m = asf; const auto &f = fail[X40_FAIL_PITOT]; if (f.on) { int kd = (int)f.v; if (kd <= 1) m = 0; else if (kd == 2) { if (frz < 0) frz = asf; m = frz; } else m = asf*.7; } else frz = -1; aspd10 = m; }
    link = !(fail[X40_FAIL_RC].on) && (script || (rng2.u()*100 < lq+20));
    // ---- servos: 50 Hz frames, delay, rate limit under load, backlash, failures
    int fr = (int)(ac.srv_frame/dt+.5), dl = (int)(ac.srv_delay/dt+.5); if (k%fr == 0) { for (int j = 0; j < 4; j++) { for (int i = 7; i > 0; i--) q[j][i] = q[j][i-1]; q[j][0] = cm[j]; } for (int i = 7; i > 0; i--) qd[i] = qd[i-1]; qd[0] = cmd; }
    { int phs = k%fr, ni = phs >= dl ? 0 : (dl-phs+fr-1)/fr; if (ni > 7) ni = 7; double qq = .5*pl.rho*pl.ao.V*pl.ao.V*ac.hmc*ac.hmc, Tq = ac.srv_torque*.0980665*ac.srv_mix, c0 = ac.hm0+ac.hma*clampd(pl.ao.alpha, -15, 15); static const int fx[4] = {X40_FAIL_SERVO_INL, X40_FAIL_SERVO_INR, X40_FAIL_SERVO_OUTL, X40_FAIL_SERVO_OUTR};
      for (int i = 0; i < 4; i++) { double hm = (c0+ac.hmd*clampd(sv[i], -30, 30))*qq*(i < 2 ? ac.hmb : ac.hmbo), sf = Tq/std::max(fabs(hm), 1e-6), v = (q[i][ni]-sv[i])/ac.srv_tau, op = (v*hm < 0) ? clampd(1-1/sf, 0.05, 1) : 1, rl = ac.srv_rate*op; v = clampd(v, -rl, rl); const auto &f = fail[fx[i]]; if (f.on) { if (f.on == 1) v = 0; else if (f.on == 2) v = clampd((f.v-sv[i])/ac.srv_tau, -ac.srv_rate, ac.srv_rate); else v = clampd((c0/-ac.hmd-sv[i])/.04, -400, 400); } if (Vb < 5) v = 0; sv[i] += v*dt; double Lh = ac.srv_lash*.5; p[i] = clampd(p[i], sv[i]-Lh, sv[i]+Lh); }
      double v = clampd((qd[ni]-sd)/ac.srv_tau, -ac.rud_rate, ac.rud_rate); if (fail[X40_FAIL_RUDDER].on) v = 0; sd += v*dt; ss += clampd((cms-ss)/ac.srv_tau, -300, 300)*dt; }
    u.dL = p[0]; u.dR = p[1]; u.dL2 = p[2]; u.dR2 = p[3]; u.dr = sd; u.steer = ss;
    // ---- integrate (midpoint)
    if (bench.on) benchStep();
    else if (live) { State k1, k2, m; pl.deriv(s, u, dt, k1, &nz, acc); AeroOut a0 = pl.ao; double F0[24]; memcpy(F0, pl.cpF, sizeof F0); bool cont = false; double ve[3]; for (int i = 0; i < 3; i++) ve[i] = C[i][0]*s.vb[0]+C[i][1]*s.vb[1]+C[i][2]*s.vb[2]; double sp = sqrt(ve[0]*ve[0]+ve[1]*ve[1]+ve[2]*ve[2]);
        for (size_t i = 0; i < ac.contacts.size() && i < 24; i++) if (pl.cpF[i] > 0) { cont = true; const Contact &c = ac.contacts[i]; if (script) continue; double rx = (c.y-ac.cgy)/1000, ry = (c.x-ac.cgx)/1000, rz = -(c.z-ac.cgz)/1000, vd = ve[2]+C[2][0]*(s.w[1]*rz-s.w[2]*ry)+C[2][1]*(s.w[2]*rx-s.w[0]*rz)+C[2][2]*(s.w[0]*ry-s.w[1]*rx); Ground gg = wd.at(N, E);
            if (gg.water) { if (!crash) crashNow(X40_CRASH_WATER, (int)i, sp); continue; }
            if (c.kind <= 1) { double lim = c.kind == 0 ? ac.lim_nose : ac.lim_main; if (pl.cpF[i] > lim) { pl.gear_ok[c.kind == 0 ? 0 : c.x > 0 ? 2 : 1] = false; } }
            else if (c.kind == PropDisc) { int j = c.x > 0; if (fabs(s.thr[j]) > .1) pl.kT_mot[j] = 0; }
            else if (c.kind == WingTip) { if (vd > 2.2 || (sp > 6 && (tip_t += dt) > .25)) { pl.broken_wing[c.x > 0] = .6; if (vd > 3.5) crashNow(X40_CRASH_GROUND, (int)i, sp); } }
            else if (c.kind == Body) { if (vd > 1.2 || sp > 6) crashNow(X40_CRASH_GROUND, (int)i, sp); }
            else if (c.kind == Skid && vd > 3.2) crashNow(X40_CRASH_GROUND, (int)i, sp); }
#define AD(d, s_, k_, hh) for (int i = 0; i < 3; i++) { d.x[i] = s_.x[i]+hh*k_.x[i]; d.vb[i] = s_.vb[i]+hh*k_.vb[i]; d.w[i] = s_.w[i]+hh*k_.w[i]; } for (int i = 0; i < 4; i++) d.q[i] = s_.q[i]+hh*k_.q[i]; for (int i = 0; i < 2; i++) d.thr[i] = s_.thr[i]+hh*k_.thr[i];
        AD(m, s, k1, .5*dt) pl.deriv(m, u, 0, k2, nullptr, nullptr); AD(s, s, k2, dt) { double nn = 0; for (int i = 0; i < 4; i++) nn += s.q[i]*s.q[i]; nn = sqrt(nn); for (int i = 0; i < 4; i++) s.q[i] /= nn; } pl.ao = a0; memcpy(pl.cpF, F0, sizeof F0);
        if (!script && !crash && k%2 == 0) { const double P[5][3] = {{0, ac.nose_y, 0}, {-ac.tip_x, ac.tip_y, 0}, {ac.tip_x, ac.tip_y, 0}, {0, -300, 40}, {0, 0, 0}}; for (int j = 0; j < 5; j++) { double rx = (P[j][1]-ac.cgy)/1000, ry = P[j][0]/1000, rz = -(P[j][2]-ac.cgz)/1000, e_ = s.x[1]+C[1][0]*rx+C[1][1]*ry+C[1][2]*rz, n_ = s.x[0]+C[0][0]*rx+C[0][1]*ry+C[0][2]*rz, a_ = -(s.x[2]+C[2][0]*rx+C[2][1]*ry+C[2][2]*rz); int hk = wd.hit(e_, n_, a_, .05); if (hk) { crashNow(hk, 100+j, sp); double kb = hk == X40_CRASH_TREE ? .35 : -.15; for (double &x : s.vb) x *= kb; for (double &x : s.w) x = x*.5+(rng2.u()-.5)*6; break; } } }
        if (!script && !crash && (nz > 12 || nz < -7) && !cont) crashNow(X40_CRASH_STRUCTURE, 200, sp);
        if (!std::isfinite(s.vb[0]+s.w[0]+s.x[2])) { int st = start; place(st); }
        if (crash) { for (double &x : s.w) x *= 1-1.5*dt*(cont ? 4 : 0); }
        double cth = cos(ps), sth = sin(ps); wspd = ve[0]*cth+ve[1]*sth; for (int i = 0; i < 3; i++) { double tr = 0; for (size_t j = 0; j < ac.contacts.size() && j < 24; j++) if (ac.contacts[j].kind <= 1 && (ac.contacts[j].kind == 0 ? 0 : ac.contacts[j].x > 0 ? 2 : 1) == i) tr = ac.k_wire > 0 ? (i == 0 ? clampd((pl.cpF[j]-ac.f_strut)/ac.k_strut, 0, ac.s_strut) : pl.cpF[j]/ac.k_wire) : pl.cpF[j]/ac.contacts[j].k; trav[i] = tr; } }
    if (script && Q.count("cb")) {}
    trace(pw);
    // ---- what the flight controller's sensors see
    double wdot[3]; for (int i = 0; i < 3; i++) { wdot[i] = live ? (s.w[i]-wo[i])/dt : 0; wo[i] = s.w[i]; } const double *ri_ = ac.imu.data(); double wx_ = s.w[0], wy = s.w[1], wz = s.w[2]; double ai[3] = {acc[0]+wdot[1]*ri_[2]-wdot[2]*ri_[1]+wy*(wx_*ri_[1]-wy*ri_[0])-wz*(wz*ri_[0]-wx_*ri_[2]), acc[1]+wdot[2]*ri_[0]-wdot[0]*ri_[2]+wz*(wy*ri_[2]-wz*ri_[1])-wx_*(wx_*ri_[1]-wy*ri_[0]), acc[2]+wdot[0]*ri_[1]-wdot[1]*ri_[0]+wx_*(wz*ri_[0]-wx_*ri_[2])-wy*(wy*ri_[2]-wz*ri_[1])};
    quat_dcm(s.q, C); in->t = t+dt; in->lq = script ? -1 : link ? (int)(lq+.5) : 0; for (int i = 0; i < 3; i++) { in->gyro[i] = s.w[i]; in->accel[i] = clampd(ai[i], -156, 156); in->vel[i] = C[i][0]*s.vb[0]+C[i][1]*s.vb[1]+C[i][2]*s.vb[2]; } in->pos[0] = s.x[0]-home[0]; in->pos[1] = s.x[1]-home[1]; in->pos[2] = s.x[2]-home[2]; for (int i = 0; i < 4; i++) in->quat[i] = s.q[i];
    in->airspeed = std::max(aspd10*sqrt(pl.rho/1.225), 0.0); in->wind[0] = u.windN; in->wind[1] = u.windE; in->batt_v = Vb; in->batt_a = Ib; in->rpm[0] = fabs(rpm[0]); in->rpm[1] = fabs(rpm[1]); rangefinder(); in->rng = rngv;
    /* the receiver sees the sticks one ELRS packet + output frame later */
    if (k%2 == 0) { for (int i = 0; i < 4; i++) rq[ri%16][i] = (float)rcp[1+i]; ri++; } in->rc_valid = link; for (int i = 0; i < 16; i++) in->rc[i] = (uint16_t)(rcp[1+i]); if (!script) { int j = std::max(0, ri-1-rc_delay); for (int i = 0; i < 4; i++) in->rc[i] = (uint16_t)rq[j%16][i]; }
    if (k%50 == 0) { wd.airspace(s.x[1], s.x[0], -s.x[2]-wd.ground(s.x[1], s.x[0])-hubh(), asl, asz, asr, asd, aslim); if (asl < 2 && hypot(s.x[1]-wd.pilot_e, s.x[0]-wd.pilot_n) > 400 && !wd.flat) { asl = 2; asr = X40_AR_VLOS; asd = hypot(s.x[1]-wd.pilot_e, s.x[0]-wd.pilot_n); } }
    if (k%2 == 0) publish(); cpu += .002*((wall()-c0t)/dt-cpu); k++;
}
void X40Core::publish() {
    X40Snap o; memset(&o, 0, sizeof o); double C[3][3]; quat_dcm(s.q, C); double f, th_, y; dcm_euler(C, f, th_, y); o.t = t+dt; o.pos[0] = s.x[1]; o.pos[1] = s.x[0]; o.pos[2] = -s.x[2]; double v[3]; for (int i = 0; i < 3; i++) { v[i] = C[i][0]*s.vb[0]+C[i][1]*s.vb[1]+C[i][2]*s.vb[2]; o.vel[i] = v[i]; o.rate[i] = s.w[i]*R2D; } for (int i = 0; i < 4; i++) o.quat[i] = s.q[i]; o.euler[0] = f*R2D; o.euler[1] = th_*R2D; o.euler[2] = y*R2D;
    double g = wd.ground(s.x[1], s.x[0]); o.agl = -s.x[2]-g-hubh(); o.height_home = -(s.x[2]-home[2]); o.airspeed = pl.ao.V; o.ias_sensor = aspd10; o.groundspeed = hypot(v[0], v[1]); o.climb = -v[2]; o.alpha = pl.ao.alpha; o.beta = pl.ao.beta; o.nz = nz; o.dist_home = hypot(s.x[0]-home[0], s.x[1]-home[1]);
    for (int i = 0; i < 4; i++) o.elevon[i] = p[i]; o.rudder = sd; o.steer = ss; for (int i = 0; i < 2; i++) { o.motor[i] = s.thr[i]; o.rpm[i] = pl.kT_mot[i] > 0 || !crash ? rpm[i] : 0; o.thrust[i] = pl.T[i]*pl.kT_mot[i]; } o.volt = Vb; o.amp = Ib; o.soc = pl.soc; o.mah = mAh; o.stall = pl.ao.nstall; o.cl = pl.ao.CL; o.cd = pl.ao.CD; o.wind[0] = u.windN; o.wind[1] = u.windE; o.wind[2] = u.windD; o.turb = sigNow;
    for (size_t j = 0; j < ac.contacts.size() && j < 24; j++) { if (pl.cpF[j] > 0) o.on_ground = 1; if (ac.contacts[j].kind <= 1) o.wheel_force[ac.contacts[j].kind == 0 ? 0 : ac.contacts[j].x > 0 ? 2 : 1] = pl.cpF[j]; } for (int i = 0; i < 3; i++) { o.wheel_travel[i] = trav[i]; o.gear_ok[i] = pl.gear_ok[i]; } o.wheel_speed = wspd; o.crash = crash; o.crash_part = crash_part; o.crash_speed = crash_v; o.broken = broken; o.in_water = inwater;
    o.fc_mode = fmode; o.armed = farmed; memcpy(o.mode_name, fname, sizeof o.mode_name); o.range = rngv; o.braking = braking; o.rc_link = link; o.rssi_dbm = rssi; o.lq = fail[X40_FAIL_RC].on ? 0 : lq; for (int i = 0; i < 16; i++) o.ch[i] = (int)rcp[1+i]; o.as_level = asl; o.as_zone = asz; o.as_reason = asr; o.as_dist = asd; o.as_limit = aslim; o.ready = ready; o.cpu_load = cpu;
    { std::lock_guard<std::mutex> l(mx); ring[ns++%NS] = o; }
    if (!script && (ready || !realtime) && !bench.on && !hfreeze && k%4 == 0) { std::lock_guard<std::mutex> l(hmx); if (hist.empty()) hist.resize(NH); hist[nh++%NH] = o; if (crash) hfreeze = true; } }
/* TFmini-S under the belly: distance along the beam, 2 cm noise, nothing beyond its range, over water or at steep angles */
void X40Core::rangefinder() {
    rngv = -1; if (ac.rng_max <= 0) return; double C[3][3]; quat_dcm(s.q, C); double ct = C[2][2], d;
    if (bench.on) d = ac.rng_h+bench.e[3]; else if (script) { double f, th_, y; dcm_euler(C, f, th_, y); d = (-s.x[2]-hubh()+ac.rng_h)/std::max(cos(f)*cos(th_), .3); }
    else { if (ct < .3) return; double b[3] = {(ac.rng_pos[1]-ac.cgy)/1000, (ac.rng_pos[0]-ac.cgx)/1000, -(ac.rng_pos[2]-ac.cgz)/1000}, p_[3]; for (int i = 0; i < 3; i++) p_[i] = s.x[i]+C[i][0]*b[0]+C[i][1]*b[1]+C[i][2]*b[2]; d = (-p_[2]-wd.ground(p_[1], p_[0]))/ct; for (int j = 0; j < 2 && d < 12; j++) d = (-p_[2]-wd.ground(p_[1]+C[1][2]*d, p_[0]+C[0][2]*d))/ct; if (d < ac.rng_max+1 && wd.at(p_[0]+C[0][2]*d, p_[1]+C[1][2]*d).water) return; }
    d += .02*(rng2.u()-.5)*2; if (d < ac.rng_max && d > .05) rngv = d; }
/* the aircraft stands on the bench or is held by hand: attitude and lift follow the request, the motors run without moving it */
void X40Core::benchStep() {
    double q0[4]; memcpy(q0, s.q, sizeof q0); for (int i = 0; i < 4; i++) bench.e[i] += clampd((bench.want[i]-bench.e[i])*dt/.10, i < 3 ? -.5 : -.003, i < 3 ? .5 : .003); euler_quat(bench.e[0]*D2R, bench.e[1]*D2R, bench.yaw0+bench.e[2]*D2R, s.q); double dt4 = 0; for (int i = 0; i < 4; i++) dt4 += q0[i]*s.q[i]; if (dt4 < 0) for (double &x : s.q) x = -x;
    double *a = q0, *b = s.q, v[3] = {a[0]*b[1]-a[1]*b[0]-a[2]*b[3]+a[3]*b[2], a[0]*b[2]+a[1]*b[3]-a[2]*b[0]-a[3]*b[1], a[0]*b[3]-a[1]*b[2]+a[2]*b[1]-a[3]*b[0]}; double C[3][3]; quat_dcm(s.q, C); for (int i = 0; i < 3; i++) { s.w[i] = 2*v[i]/dt; s.vb[i] = 0; acc[i] = -C[2][i]*G0; } s.x[2] = bench.x2-bench.e[3];
    for (int i = 0; i < 2; i++) { s.thr[i] += (u.thc[i]-s.thr[i])/ac.mot_tau*dt; pl.T[i] = fabs(s.thr[i]) > .03 ? pl.thrust1(s.thr[i], 0) : 0; } pl.ao = AeroOut(); pl.ao.V = 0; nz = 1; for (double &x : pl.cpF) x = 0; for (double &x : trav) x = 0; wspd = 0; }
void X40Core::trace(const uint16_t *pw) {
    if (!rec || k%10) return; double C[3][3]; quat_dcm(s.q, C); double f, th_, y; dcm_euler(C, f, th_, y); double v[3]; for (int i = 0; i < 3; i++) v[i] = C[i][0]*s.vb[0]+C[i][1]*s.vb[1]+C[i][2]*s.vb[2]; double hagl = -s.x[2]-wd.ground(s.x[1], s.x[0])-hubh();
    fprintf(rec, "%.3f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.1f,%.1f,%.1f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%.3f,%.2f,%.2f,%.2f,%.1f,%.4f,%.0f,%.0f,%.0f,%.0f,%d\n", t-(script ? T0 : 0), s.x[0], s.x[1], hagl, f*R2D, th_*R2D, y*R2D, pl.ao.V, pl.ao.alpha, pl.ao.beta, s.w[0]*R2D, s.w[1]*R2D, s.w[2]*R2D, p[0], p[1], p[2], p[3], sd, s.thr[0], s.thr[1], nz, v[2], Vb, Ib, pl.soc, rcp[1], rcp[2], rcp[3], rcp[4], crash); }

// -------------------------------------------------------------------------------------------- C interface
static void seterr(char *e, int n, const std::string &m) { if (e && n > 0) { strncpy(e, m.c_str(), n-1); e[n-1] = 0; } }
static X40Core *g_active;
extern "C" {
X40Core *x40_create(void) { X40Core *c = new X40Core; memset(c->ring, 0, sizeof c->ring); for (double &x : c->rcp) x = 1500; c->rcp[3] = 988; return c; }
void x40_destroy(X40Core *c) { if (c && !c->running) delete c; }
int x40_load_aircraft(X40Core *c, const char *dir, char *err, int n) { std::string e; Aircraft a; if (!a.load(dir, e)) { seterr(err, n, e); return 0; } if (a.surf.size() < 6 || a.contacts.empty()) { seterr(err, n, "aircraft.json: 6 control surfaces and the contact points are needed"); return 0; } c->ac = a; c->pl.ac = &c->ac; c->bk.stop(); c->bk.load(dir, a); c->loaded = true; return 1; }
int x40_load_field(X40Core *c, const char *dir, char *err, int n) { World w; if (dir && *dir) { std::string e; if (!w.load(dir, e)) { seterr(err, n, e); return 0; } } if (c->running) { std::unique_lock<std::mutex> l(c->mx); c->wnext = new World(std::move(w)); c->want_reset = 0; bool p = c->paused; c->paused = false; c->cv.notify_all(); c->cv.wait_for(l, std::chrono::seconds(5), [&] { return c->wnext == nullptr; }); c->paused = p; return c->wnext == nullptr; } c->wd = std::move(w); c->pl.gnd = &c->wd; return 1; }
int x40_start(X40Core *c, const char *workdir, int si, int realtime, char *err, int n) {
    if (!c->loaded) { seterr(err, n, "no aircraft loaded"); return 0; } if (g_active) { seterr(err, n, "the flight controller is already running"); return 0; }
    c->pl.gnd = &c->wd; c->pl.stick = !c->script; c->workdir = workdir; mkdir(workdir, 0755); std::string pf = c->workdir+"/x40.parm";
    if (!c->script) { FILE *a = fopen(c->ac.param_file.c_str(), "r"), *o = fopen(pf.c_str(), "w"); if (!a || !o) { seterr(err, n, "cannot read the parameter file "+c->ac.param_file); if (a) fclose(a); if (o) fclose(o); return 0; } std::map<std::string, std::string> P; char ln[256]; while (fgets(ln, 256, a)) { if (ln[0] == '#') continue; for (char *q = ln; *q; q++) if (*q == ',') *q = ' '; char k[64], v[64]; if (sscanf(ln, "%63s %63s", k, v) == 2) P[k] = v; } fclose(a);
        extern const char *x40_sitl_over; std::string ov = x40_sitl_over; size_t i = 0; while (i < ov.size()) { size_t j = ov.find('\n', i); if (j == std::string::npos) j = ov.size(); char k[64], v[64]; if (sscanf(ov.substr(i, j-i).c_str(), "%63s %63s", k, v) == 2) P[k] = v; i = j+1; }
        for (auto &q : c->ac.fc_over) P[q.first] = std::to_string(q.second); for (auto &q : P) fprintf(o, "%s %s\n", q.first.c_str(), q.second.c_str()); fclose(o); }
    c->params = pf; c->loadServo(pf); c->rng.seed(c->script && c->Q.count("seed") ? c->Q["seed"] : c->wx.seed); c->rng2.seed(c->wx.seed+77); for (auto &q : c->th) q = {c->rng2.u()*900, c->rng2.u()*900, 25+25*c->rng2.u(), .5+.6*c->rng2.u()}; c->place(si); for (int i = 0; i < 3; i++) c->home[i] = c->s.x[i];
    { double f = c->wd.starts[c->start].hdg; double la = c->wd.lat+c->home[0]/111132.95, lo = c->wd.lon+c->home[1]/(111319.49*cos(c->wd.lat*D2R)); c->cfg.lat = la; c->cfg.lon = lo; c->cfg.alt = c->wd.flat ? 10 : -c->home[2]; c->cfg.hdg = f; if (c->script) c->home[2] += -c->hubh()*0; }
    c->home[2] = c->s.x[2]; if (c->script) c->home[2] = -c->hubh(); c->cfg.workdir = c->workdir.c_str(); c->cfg.defaults = c->params.c_str(); c->realtime = realtime; c->running = true; g_active = c; c->quit = false; if (!c->script) c->T0 = 0;
    pthread_t th; pthread_attr_t at; pthread_attr_init(&at); pthread_attr_setstacksize(&at, 8<<20);
#ifdef __APPLE__
    pthread_attr_set_qos_class_np(&at, QOS_CLASS_USER_INTERACTIVE, 0);
#endif
    pthread_create(&th, &at, [](void *v) -> void * { X40Core *c = (X40Core *)v; x40fc_run(&c->cfg, X40Core::cb, c); c->running = false; g_active = nullptr; return nullptr; }, c); pthread_detach(th); return 1; }
void x40_set_radio(X40Core *c, const X40Radio *r) { std::lock_guard<std::mutex> l(c->mx); c->radio = *r; }
void x40_set_weather(X40Core *c, const X40Weather *w) { std::lock_guard<std::mutex> l(c->mx); c->wx = *w; }
void x40_set_failure(X40Core *c, int k, int on, float v) { if (k < 0 || k >= X40_FAIL_COUNT) return; { std::lock_guard<std::mutex> l(c->mx); c->fail[k].on = on; c->fail[k].v = v; c->fail[k].t = c->t; } if (k == X40_FAIL_GPS) x40fc_param_set("SIM_GPS1_ENABLE", on ? 0 : 1); if (k == X40_FAIL_BARO) x40fc_param_set("SIM_BARO_DISABLE", on); if (k == X40_FAIL_COMPASS) x40fc_param_set("SIM_MAG1_FAIL", on); }
void x40_set_battery(X40Core *c, float s) { std::lock_guard<std::mutex> l(c->mx); c->want_soc = s; }
void x40_reset(X40Core *c, int i) { std::lock_guard<std::mutex> l(c->mx); c->want_reset = i; }
void x40_pause(X40Core *c, int p) { { std::lock_guard<std::mutex> l(c->mx); c->paused = p; } c->cv.notify_all(); }
void x40_set_rate(X40Core *c, float r) { std::lock_guard<std::mutex> l(c->mx); c->w0 = wall(); c->t0 = c->t; c->rate = std::max(.05f, std::min(r, 8.f)); }
double x40_now(X40Core *c) { std::lock_guard<std::mutex> l(c->mx); if (!c->ready || c->paused) return c->ns ? c->ring[(c->ns-1)%X40Core::NS].t : 0; return c->t0+(wall()-c->w0)*c->rate-.006; }
static void mixSnap(const X40Snap &a, const X40Snap &b, double t, X40Snap *o) {
    *o = b; double d = b.t-a.t; if (d <= 0 || d > .05) return; double f = clampd((t-a.t)/d, 0, 1.5), e = 0; for (int i = 0; i < 3; i++) e += fabs(b.pos[i]-a.pos[i]); if (e > 2) return;
    for (int i = 0; i < 3; i++) o->pos[i] = a.pos[i]+(b.pos[i]-a.pos[i])*f; double dt4 = 0; for (int i = 0; i < 4; i++) dt4 += a.quat[i]*b.quat[i]; double sg = dt4 < 0 ? -1 : 1, nn = 0; for (int i = 0; i < 4; i++) { o->quat[i] = a.quat[i]+(sg*b.quat[i]-a.quat[i])*f; nn += o->quat[i]*o->quat[i]; } nn = sqrt(nn); for (float &q : o->quat) q /= nn; for (int i = 0; i < 4; i++) o->elevon[i] = a.elevon[i]+(b.elevon[i]-a.elevon[i])*f; o->rudder = a.rudder+(b.rudder-a.rudder)*f; o->steer = a.steer+(b.steer-a.steer)*f; for (int i = 0; i < 3; i++) o->vel[i] = a.vel[i]+(b.vel[i]-a.vel[i])*f; o->t = a.t+d*f; }
int x40_hist_info(X40Core *c, double *t0, double *t1, int *crashed) { std::lock_guard<std::mutex> l(c->hmx); if (c->nh < 2) return 0; long lo = std::max(0L, c->nh-X40Core::NH); long i = lo; while (i < c->nh-1 && !c->hist[i%X40Core::NH].armed) i += 1; if (i >= c->nh-2) i = lo; if (t0) *t0 = std::max(c->hist[lo%X40Core::NH].t, c->hist[i%X40Core::NH].t-1); if (t1) *t1 = c->hist[(c->nh-1)%X40Core::NH].t; if (crashed) *crashed = c->hfreeze; return 1; }
int x40_hist_get(X40Core *c, double t, X40Snap *o) { std::lock_guard<std::mutex> l(c->hmx); if (c->nh < 2) return 0; long lo = std::max(0L, c->nh-X40Core::NH), hi = c->nh-1, a = lo, b = hi; while (b-a > 1) { long m = (a+b)/2; if (c->hist[m%X40Core::NH].t <= t) a = m; else b = m; } mixSnap(c->hist[a%X40Core::NH], c->hist[b%X40Core::NH], std::min(std::max(t, c->hist[a%X40Core::NH].t), c->hist[b%X40Core::NH].t), o); return 1; }
int x40_hist_path(X40Core *c, double t0, double t1, float *out, int cap) { std::lock_guard<std::mutex> l(c->hmx); if (c->nh < 2 || cap < 2) return 0; long lo = std::max(0L, c->nh-X40Core::NH), hi = c->nh-1; int n = 0; double step = std::max((t1-t0)/(cap-1), .02), next = t0; for (long i = lo; i <= hi && n < cap; i++) { const X40Snap &s = c->hist[i%X40Core::NH]; if (s.t < next || s.t > t1) continue; next = s.t+step; out[n*4] = s.pos[0]; out[n*4+1] = s.pos[1]; out[n*4+2] = s.pos[2]; out[n*4+3] = s.t; n++; } return n; }
void x40_bench(X40Core *c, int on, float roll, float pitch, float yaw, float lift) { std::lock_guard<std::mutex> l(c->mx); c->bench.req = on; c->bench.want[0] = roll; c->bench.want[1] = pitch+c->ac.att_static; c->bench.want[2] = yaw; c->bench.want[3] = lift; }
void x40_snapshot(X40Core *c, double t, X40Snap *o) {
    std::lock_guard<std::mutex> l(c->mx); if (!c->ns) { memset(o, 0, sizeof *o); return; } long hi = c->ns-1, lo = std::max(0L, c->ns-X40Core::NS+1); while (hi > lo && c->ring[(hi-1)%X40Core::NS].t > t) hi--; const X40Snap &b = c->ring[hi%X40Core::NS], &a = c->ring[std::max(lo, hi-1)%X40Core::NS]; mixSnap(a, b, t, o); }
int x40_zone_count(X40Core *c) { return (int)c->wd.zones.size(); }
int x40_zone(X40Core *c, int i, X40Zone *o) { if (i < 0 || i >= (int)c->wd.zones.size()) return 0; const Zone &z = c->wd.zones[i]; memset(o, 0, sizeof *o); strncpy(o->name, z.name.c_str(), 95); strncpy(o->rule, z.rule.c_str(), 159); o->kind = z.kind; o->limit = z.limit; o->npt = (int)z.p.size()/2; o->pts = z.p.data(); return 1; }
float x40_ground(X40Core *c, float e, float n) { return c->wd.ground(e, n); } int x40_surface(X40Core *c, float e, float n) { return c->wd.surface(e, n); } float x40_top(X40Core *c, float e, float n) { return c->wd.topAt(e, n); }
static double *dvar(X40Core *c, const std::string &n) { Aircraft &a = c->ac; static const std::map<std::string, double Aircraft::*> M = {{"m",&Aircraft::m},{"Ixx",&Aircraft::Ixx},{"Iyy",&Aircraft::Iyy},{"Izz",&Aircraft::Izz},{"Ixz",&Aircraft::Ixz},{"cgx",&Aircraft::cgx},{"cgy",&Aircraft::cgy},{"cgz",&Aircraft::cgz},{"clmax",&Aircraft::clmax},{"clmo",&Aircraft::clmo},{"asym",&Aircraft::asym},{"CD0",&Aircraft::CD0},{"kInd",&Aircraft::kInd},{"kT",&Aircraft::kT},{"cap",&Aircraft::cap},{"eta_e",&Aircraft::eta_e},{"eta_a",&Aircraft::eta_a},{"eta_r",&Aircraft::eta_r},{"kClb",&Aircraft::kClb},{"kCnb",&Aircraft::kCnb},{"kCnr",&Aircraft::kCnr},{"kClp",&Aircraft::kClp},{"kCmq",&Aircraft::kCmq},{"dCm0",&Aircraft::dCm0},{"srv_rate",&Aircraft::srv_rate},{"srv_delay",&Aircraft::srv_delay},{"srv_tau",&Aircraft::srv_tau},{"srv_lash",&Aircraft::srv_lash},{"mot_tau",&Aircraft::mot_tau},{"mu_roll",&Aircraft::mu_roll}}; auto i = M.find(n); return i == M.end() ? nullptr : &(a.*(i->second)); }
int x40_design_set(X40Core *c, const char *n, double v) { std::lock_guard<std::mutex> l(c->mx); double *p = dvar(c, n); if (!p || !std::isfinite(v)) return 0; *p = v; return 1; }
int x40_design_get(X40Core *c, const char *n, double *v) { double *p = dvar(c, n); if (!p) return 0; *v = *p; return 1; }
int x40_break_info(X40Core *c, int *nb, int *mb, double *t0, double *len, int *fin) { if (!c->bk.active()) return 0; if (nb) *nb = (int)c->bk.body0.size(); if (mb) *mb = c->bk.mainBody; if (t0) *t0 = c->bk.t0; if (len) *len = c->bk.length(); if (fin) *fin = c->bk.finished(); return 1; }
int x40_break_pose(X40Core *c, double since, float *out, int nb) { return c->bk.active() ? c->bk.pose(since, out, nb) : 0; }
int x40_break_report(X40Core *c, X40Damage *out, int cap) { return c->bk.active() ? c->bk.report(out, cap) : 0; }
int x40_record(X40Core *c, const char *path) { std::lock_guard<std::mutex> l(c->mx); if (c->rec) { fclose(c->rec); c->rec = nullptr; } if (path) { c->rec = fopen(path, "w"); if (!c->rec) return 0; fprintf(c->rec, "t,x,y,h,phi,th,psi,V,al,be,p,q,r,dL,dR,dL2,dR2,dr,thrL,thrR,nz,vz,Vbus,Ibat,soc,rc1,rc2,rc3,rc4,crash\n"); } return 1; }
}
const char *x40_sitl_over =
    "SERIAL0_PROTOCOL 2\nSERIAL0_BAUD 921\nGPS1_TYPE 1\nARSPD_TYPE 2\nARSPD_PIN 1\nSIM_ARSPD_RATIO 1.63\nSIM_ARSPD_RND 2.0\nBATT_VOLT_PIN 13\nBATT_CURR_PIN 12\nBATT_VOLT_MULT 10.1\nBATT_AMP_PERVLT 17.0\n"
    "INS_ACCOFFS_X 0.001\nINS_ACCOFFS_Y 0.001\nINS_ACCOFFS_Z 0.001\nINS_ACCSCAL_X 1.001\nINS_ACCSCAL_Y 1.001\nINS_ACCSCAL_Z 1.001\nINS_GYR_CAL 1\nSIM_IMU_COUNT 1\nSIM_BARO_COUNT 1\nSIM_RATE_HZ 500\nSIM_ESC_TELEM 1\n"
    "SIM_MAG2_DEVID 0\nSIM_MAG3_DEVID 0\nSIM_MAG4_DEVID 0\nSIM_MAG5_DEVID 0\nSIM_MAG6_DEVID 0\nSIM_MAG7_DEVID 0\nSIM_MAG8_DEVID 0\nSIM_MAG1_OFS_X 5\nSIM_MAG1_OFS_Y 13\nSIM_MAG1_OFS_Z -18\nCOMPASS_OFS_X 5\nCOMPASS_OFS_Y 13\nCOMPASS_OFS_Z -18\nSIM_MAG_RND 2\nSIM_GYR1_RND 0.5\nSIM_ACC1_RND 0.3\n"
    "RC1_MIN 988\nRC1_MAX 2012\nRC1_TRIM 1500\nRC2_MIN 988\nRC2_MAX 2012\nRC2_TRIM 1500\nRC4_MIN 988\nRC4_MAX 2012\nRC4_TRIM 1500\nINS_ACC2OFFS_X 0\nINS_ACC2OFFS_Y 0\nINS_ACC2OFFS_Z 0\nINS_ACC2SCAL_X 0\nINS_ACC2SCAL_Y 0\nINS_ACC2SCAL_Z 0\nOSD_TYPE 5\n";
