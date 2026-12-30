#include "aircraft.hpp"
namespace x40 {
double itp(const std::vector<double> &xs, const std::vector<double> &ys, double x) { size_t n = xs.size(); if (x <= xs[0]) return ys[0]; if (x >= xs[n-1]) return ys[n-1]; size_t i = 0; while (x > xs[i+1]) i++; return ys[i] + (ys[i+1]-ys[i])*(x-xs[i])/(xs[i+1]-xs[i]); }
/* v5.24 and later: soft wheel foam in series with the wire of the main leg, or with the nose spring (preload, travel, then the bare leg) */
double gear_load(const Aircraft &a, double pen, bool nose) {
    auto foam = [&](double N, double xk) { double F1 = a.k_foam*xk; return N <= F1 ? N/a.k_foam : xk+(N-F1)/a.k_foam2; };
    auto strut = [&](double N) { if (a.k_strut <= 0 || N <= a.f_strut) return N/a.k_leg; double x = (N-a.f_strut)/a.k_strut; if (x > a.s_strut) x = a.s_strut; return x+N/a.k_leg; };
    double lo = 0, hi = 400; for (int i = 0; i < 22; i++) { double m = .5*(lo+hi), x = nose ? foam(m, a.x_foamn)+strut(m) : foam(m, a.x_foam)+m/a.k_wire; if (x < pen) lo = m; else hi = m; } return lo; }
double gear_load_set(const Aircraft &a, double pen, double f, double add, double &set) {
    if (a.wire_F.empty()) return gear_load(a, pen, false);
    auto foam = [&](double N) { double F1 = a.k_foam*a.x_foam; return N <= F1 ? N/a.k_foam : a.x_foam+(N-F1)/a.k_foam2; };
    auto plastic = [&](double N) { double T = N*f+add; return T <= a.wire_F.front() ? 0.0 : itp(a.wire_F, a.wire_set, T)*1e-3; };        // deformation theory: the set that belongs to the largest load so far
    double top = std::max(1.0, (a.wire_max-add)/std::max(f, .3)), lo = 0, hi = std::min(400.0, top); for (int i = 0; i < 24; i++) { double m = .5*(lo+hi), x = foam(m)+m/a.k_wire+std::max(set, plastic(m)); if (x < pen) lo = m; else hi = m; }
    set = std::max(set, plastic(lo)); return lo; }
#define NUM(j, k) if (j.has(#k)) k = j[#k].num(k)
bool Aircraft::load(const std::string &d, std::string &err) {
    dir = d; Json j; if (!Json::load(d + "/aircraft.json", j, err)) return false; raw = j;
    id = j["id"].str(); name = j["name"].str(); version = j["version"].str(); param_file = d + "/" + j["fc"]["param_file"].str(); for (auto &k : j["fc"]["override"].o) fc_over[k.first] = k.second.num();
    const Json &q = j["mass"]; NUM(q, m); NUM(q, Ixx); NUM(q, Iyy); NUM(q, Izz); NUM(q, Ixz); NUM(q, cgx); NUM(q, cgy); NUM(q, cgz);
    const Json &a = j["aero"]; NUM(a, Sref); NUM(a, b); NUM(a, c); NUM(a, finS); NUM(a, finX); NUM(a, finZ); NUM(a, finY); NUM(a, finCant); NUM(a, finC); NUM(a, rollW);
    NUM(a, kCLa); NUM(a, kCnb); NUM(a, kClb); NUM(a, kCnr); NUM(a, kClp); NUM(a, kCmq); NUM(a, kCnda); NUM(a, dCnda); NUM(a, eta_e); NUM(a, eta_a); NUM(a, eta_r); NUM(a, dCm0); NUM(a, dNP); NUM(a, clmax); NUM(a, clmo); NUM(a, asym); NUM(a, CD0); NUM(a, kInd); NUM(a, TF); NUM(a, blank); NUM(a, khi); NUM(a, dlin); NUM(a, hm0); NUM(a, hma); NUM(a, hmd); NUM(a, hmc); NUM(a, hmb); hmbo = hmb; NUM(a, hmbo);
    const Json &t = a["tables"]; struct { const char *n; std::vector<double> *v; } L[] = {{"K_cn",&Kcn},{"K_cm",&Kcm},{"K0_cn",&K0cn},{"K0_cm",&K0cm},{"KL_cn",&KLcn},{"KL_cm",&KLcm},{"KR_cn",&KRcn},{"KR_cm",&KRcm},{"KL2_cn",&KL2cn},{"KL2_cm",&KL2cm},{"KR2_cn",&KR2cn},{"KR2_cm",&KR2cm},{"Kr_cn",&Krcn},{"Kr_cm",&Krcm},{"Kq_cn",&Kqcn},{"Kq_cm",&Kqcm},{"G_y",&Gy},{"G_S",&GS},{"G_c",&Gc},{"G_le",&Gle},{"G_sw",&Gsw},{"G_tw",&Gtw},{"G_el",&Gel},{"G_el2",&Gel2}};
    for (auto &l : L) { *l.v = t[l.n].vec(); if (l.v->empty()) { err = std::string("aircraft.json: missing table ") + l.n; return false; } }
    nw = (int)Gy.size(); nt = (int)K0cn.size(); nf = nt - nw; if (nt > 64 || nf < 0 || nf > 2 || (int)Kcn.size() != nt*nt) { err = "aircraft.json: table sizes do not fit"; return false; }
    RA = a["resid"]["RA"].vec(); for (auto &k : a["resid"].o) { if (k.first[0] == 'R' && k.first[1] == '_') R[k.first.substr(2)] = k.second.vec(); if (k.first.substr(0, 3) == "DB_") DB[k.first.substr(3)] = k.second.vec(); }
    for (const char *k : {"Clb","Clp","Clr","Cnb","Cnp","Cnr","Cnda","CYb","Cm","CL","CD"}) if (R[k].size() != RA.size()) { err = std::string("aircraft.json: missing resid R_") + k; return false; }
    const Json &p = j["propulsion"]; NUM(p, thr_k); NUM(p, kT); NUM(p, mot_tau); NUM(p, windmill); NUM(p, thr_ref); NUM(p, kQ); NUM(p, prop_d); NUM(p, poles); NUM(p, kv); NUM(p, cap); NUM(p, kRev); NUM(p, rev_dead); if (p.has("cells")) cells = (int)p["cells"].num(); T10 = p["T10"].vec(); T05 = p["T05"].vec(); T02 = p["T02"].vec(); if (p.has("Tv")) Tv = p["Tv"].num();
    for (auto &k : p["motors"].a) motors.push_back({k["x"].num(), k["y"].num(), k["z"].num(), k["tilt"].num(), (int)k["pwm"].num(), (int)k["spin"].num(1)});
    Ed = p["E_D"].vec(); Ev = p["E_V"].vec(); Es = p["E_S"].vec(); EI = p["E_I"].vec(); EU = p["E_U"].vec(); ER = p["E_R"].vec(); if (EI.size() != Ed.size()*Ev.size()*Es.size() || motors.size() != 2 || T10.size() < 3) { err = "aircraft.json: propulsion tables do not fit"; return false; }
    const Json &s = j["servo"]; NUM(s, srv_rate); NUM(s, srv_tau); NUM(s, srv_delay); NUM(s, srv_frame); NUM(s, srv_lash); NUM(s, srv_mix); NUM(s, srv_torque); NUM(s, rud_rate); NUM(s, RUD); NUM(s, steer_max); if (s.has("rud_split")) rud_split = (int)s["rud_split"].num(); if (s.has("rud_l_pwm")) rud_l_pwm = (int)s["rud_l_pwm"].num();
    for (auto &k : s["surfaces"].a) surf.push_back({(int)k["pwm"].num(), k["role"].str(), k["up"].num(), k["dn"].num(), k["trim"].num()});
    const Json &g = j["gear"]; NUM(g, att_static); NUM(g, mu_roll); NUM(g, mu_lat); NUM(g, gear_max); NUM(g, gear_base); NUM(g, wheel_z); NUM(g, wheel_r); NUM(g, k_wire); NUM(g, k_strut); NUM(g, f_strut); NUM(g, s_strut); NUM(g, k_leg); NUM(g, k_foam); NUM(g, k_foam2); NUM(g, x_foam); NUM(g, x_foamn); NUM(g, h_main); NUM(g, h_nose); NUM(g, lim_main); NUM(g, lim_nose); NUM(g, k_steer); NUM(g, t_steer); NUM(g, wire_max); if (g.has("wire_F")) { wire_F = g["wire_F"].vec(); wire_set = g["wire_set"].vec(); if (wire_F.size() != wire_set.size() || wire_F.size() < 2) { err = "aircraft.json: wire table"; return false; } }
    for (auto &k : g["contacts"].a) contacts.push_back({k["x"].num(), k["y"].num(), k["z"].num(), (int)k["kind"].num(), k["k"].num(), k["c"].num(), k["name"].str(), k["f1"].num(), k["f2"].num(), k["part"].str()});
    for (auto &c_ : contacts) { if (c_.kind == WingTip) { tip_x = fabs(c_.x)-8; tip_y = c_.y; } if (c_.kind == Body && c_.y > 300) nose_y = std::max(300.0, c_.y-12); }
    if (j.has("material")) { const Json &w = j["material"]; NUM(w, warm_T0); NUM(w, warm_k); }
    const Json &e = j["sensors"]; NUM(e, aspd_tau); NUM(e, aspd_noise); if (e.has("imu")) imu = e["imu"].vec(); NUM(e, rng_max); NUM(e, rng_h); if (e.has("rng_pos")) rng_pos = e["rng_pos"].vec(); if (j.has("radio")) { const Json &r = j["radio"]; if (r.has("model")) radio = (int)r["model"].num(); NUM(r, thr_hi); }
    const Json &v = j["camera"]; if (v.has("pos")) for (int i = 0; i < 3; i++) cam[i] = v["pos"][i].num(); if (v.has("pitch")) cam_pitch = v["pitch"].num(); if (v.has("fov")) cam_fov = v["fov"].num();
    return true;
}
}
