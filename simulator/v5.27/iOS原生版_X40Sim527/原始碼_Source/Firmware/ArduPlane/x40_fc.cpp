/* Glue between the simulator app and the embedded ArduPlane 4.7.3 (see x40_fc.h).  GPLv3, like ArduPilot. */
#include <pthread.h>
#include <string.h>
#include <stdio.h>
#include <unistd.h>
#include <string>
#include <functional>
#include <vector>
#include <map>
#include <mutex>
#include <atomic>
#define private public
#define protected public
#include "Plane.h"
#undef private
#undef protected
#include <SITL/SIM_X40.h>
#include <AP_HAL_SITL/Scheduler.h>
#include "../x40_fc.h"

#undef AP_MAIN
#define AP_MAIN x40_arduplane_main
const X40FcCfg *x40fc_cfg;
static std::mutex mtx;
static X40FcState st;
struct Txt { int sev; double t; char s[128]; };
static Txt txt[64]; static unsigned txt_w, txt_r;
static uint8_t osd_work[22][53], osd_show[22][53]; static int osd_cols=30, osd_rows=16;
struct Req { int kind; char name[20]; float v; int a, b; };
static Req req[128]; static unsigned req_w, req_r;
static std::atomic<bool> want_reboot;
extern "C" int AP_MAIN(int argc, char *const argv[]);

void x40fc_text(int sev, const char *s) {
    std::lock_guard<std::mutex> l(mtx); Txt &t = txt[txt_w++ % 64]; t.sev = sev; t.t = AP_HAL::millis()*1e-3; strncpy(t.s, s, sizeof(t.s)-1); t.s[sizeof(t.s)-1] = 0; if (txt_w-txt_r > 64) { txt_r = txt_w-64; }
}
void x40fc_panic(const char *msg) { x40fc_text(0, msg); fprintf(stderr, "ArduPlane panic: %s\n", msg); }
void x40fc_reboot_requested(void) { want_reboot = true; }
void x40fc_osd_clear(int res) { std::lock_guard<std::mutex> l(mtx); memset(osd_work, ' ', sizeof osd_work); osd_cols = res==1 ? 50 : res==2 ? 53 : 30; osd_rows = res==1 ? 18 : res==2 ? 20 : 16; }
void x40fc_osd_write(uint8_t x, uint8_t y, const char *t) { std::lock_guard<std::mutex> l(mtx); if (y >= 22) { return; } for (; *t && x < 53; x++, t++) { osd_work[y][x] = (uint8_t)*t; } }
void x40fc_osd_flush(void) { std::lock_guard<std::mutex> l(mtx); memcpy(osd_show, osd_work, sizeof osd_show); }

static uint32_t nav_at; static int nav_done;
static void do_req(const Req &r) {
    if (r.kind == 0) { AP_Param::set_by_name(r.name, r.v); }
    else if (r.kind == 1) { if (r.a) { plane.arming.arm(AP_Arming::Method::MAVLINK, !r.b); } else { plane.arming.disarm(AP_Arming::Method::MAVLINK, !r.b); } }
    else if (r.kind == 2) {   /* carried back to the start point */
        plane.arming.disarm(AP_Arming::Method::MAVLINK, false);
        nav_at = AP_HAL::millis() + 1500;   /* the sensor filters must see the aircraft at rest before the attitude is initialised */
        plane.set_mode_by_number(Mode::Number(plane.g.initial_mode.get()), ModeReason::INITIALISED);
        for (uint8_t i=0; i<AP::battery().num_instances(); i++) { AP::battery().reset_remaining_mask(1U<<i, 100); }
    }
}
/* runs on the firmware thread after every main loop */
void x40fc_loop_hook(void) {
    for (;;) { Req r; { std::lock_guard<std::mutex> l(mtx); if (req_r == req_w) { break; } r = req[req_r++ % 128]; } do_req(r); }
    if (nav_at && AP_HAL::millis() >= nav_at) {
        nav_at = 0; plane.ahrs.EKF3.X40ForceReinit(); plane.ahrs.reset();
#if AP_AIRSPEED_ENABLED
        AP::airspeed()->calibrate(false);
#endif
        plane.barometer.update_calibration(); nav_done++;
    }
    static uint32_t last; uint32_t now = AP_HAL::millis(); if (now - last < 20) { return; } last = now;
    X40FcState s; memset(&s, 0, sizeof s); s.ms = now;
    s.mode = int(plane.control_mode->mode_number()); strncpy(s.mode_name, plane.control_mode->name(), sizeof(s.mode_name)-1);
    s.can_arm = AP_Notify::flags.pre_arm_check; s.nav_resets = nav_done; s.mode_reason = int(plane.control_mode_reason);
    s.armed = hal.util->get_soft_armed(); s.flying = plane.is_flying();
    s.roll = plane.ahrs.get_roll_deg(); s.pitch = plane.ahrs.get_pitch_deg(); s.yaw = plane.ahrs.get_yaw_deg();
    s.nav_roll = plane.nav_roll_cd*0.01f; s.nav_pitch = plane.nav_pitch_cd*0.01f;
    float a; s.airspeed = plane.ahrs.airspeed_EAS(a) ? a : 0; s.groundspeed = plane.ahrs.groundspeed();
    Vector3f v; if (plane.ahrs.get_velocity_NED(v)) { s.climb = -v.z; }
    s.alt_rel = plane.relative_altitude; s.throttle = SRV_Channels::get_output_scaled(SRV_Channel::k_throttle);
    s.tgt_airspeed = plane.target_airspeed_cm*0.01f; s.tgt_alt = plane.relative_target_altitude_cm()*0.01f;
    Vector3f w = plane.ahrs.wind_estimate(); s.wind_n = w.x; s.wind_e = w.y;
    s.batt_v = AP::battery().voltage(); IGNORE_RETURN(AP::battery().current_amps(s.batt_a)); IGNORE_RETURN(AP::battery().consumed_mah(s.batt_mah)); uint8_t pc = 0; if (AP::battery().capacity_remaining_pct(pc)) { s.batt_pct = pc; }
    Location loc; if (plane.ahrs.get_location(loc)) { s.lat = loc.lat*1e-7; s.lon = loc.lng*1e-7; if (plane.ahrs.home_is_set()) { s.home_dist = loc.get_distance(plane.ahrs.get_home()); s.home_brg = degrees(loc.get_bearing(plane.ahrs.get_home())); } }
    s.wp_dist = plane.auto_state.wp_distance;
    nav_filter_status fs; if (plane.ahrs.get_filter_status(fs)) { s.ekf_flags = fs.value; }
    s.gps_fix = int(AP::gps().status()); s.gps_sats = AP::gps().num_sats();
#if AP_FENCE_ENABLED
    s.fence_breached = plane.fence.get_breaches(); s.fence_enabled = plane.fence.get_enabled_fences();
#endif
    s.rc_fs = plane.failsafe.rc_failsafe; s.failsafe_short = plane.failsafe.state == FAILSAFE_SHORT; s.failsafe_long = plane.failsafe.state == FAILSAFE_LONG;
    s.land_stage = int(plane.flight_stage); s.internal_err = AP::internalerror().errors();
    std::lock_guard<std::mutex> l(mtx); st = s;
}
static void push(const Req &r) { std::lock_guard<std::mutex> l(mtx); req[req_w++ % 128] = r; }
extern "C" {
void x40fc_run(const X40FcCfg *cfg, x40fc_step_fn fn, void *ctx) {
    x40fc_cfg = cfg; SITL::X40::step_fn = fn; SITL::X40::step_ctx = ctx; memset(osd_show, ' ', sizeof osd_show);
    if (cfg->workdir && chdir(cfg->workdir) != 0) { fprintf(stderr, "chdir %s failed\n", cfg->workdir); }
    static char a0[] = "ArduPlane"; char *argv[] = {a0, nullptr}; AP_MAIN(1, argv);
}
void x40fc_stop(void) { HALSITL::Scheduler::_should_exit = true; }
void x40fc_get(X40FcState *o) { std::lock_guard<std::mutex> l(mtx); *o = st; }
int x40fc_pop_text(int *sev, char *b, int n, double *t) { std::lock_guard<std::mutex> l(mtx); if (txt_r == txt_w) { return 0; } const Txt &x = txt[txt_r++ % 64]; *sev = x.sev; *t = x.t; strncpy(b, x.s, n-1); b[n-1] = 0; return 1; }
int x40fc_osd(uint8_t *c, int cap, int *cols, int *rows) { std::lock_guard<std::mutex> l(mtx); int k = 0; for (int y=0;y<osd_rows;y++) { for (int x=0;x<osd_cols && k<cap;x++) { c[k++] = osd_show[y][x]; } } *cols = osd_cols; *rows = osd_rows; return k; }
void x40fc_param_set(const char *name, float v) { Req r {}; r.kind = 0; strncpy(r.name, name, 16); r.v = v; push(r); }
int x40fc_param_get(const char *name, float *v) { enum ap_var_type t; AP_Param *p = AP_Param::find(name, &t); if (!p) { return 0; } *v = p->cast_to_float(t); return 1; }
void x40fc_set_origin(double lat, double lon, double alt, double hdg) { SITL::X40::moveTo = Location(int32_t(lat*1e7), int32_t(lon*1e7), int32_t(alt*100), Location::AltFrame::ABSOLUTE); SITL::X40::moveYaw = hdg; SITL::X40::move = true; }
void x40fc_arm(int arm, int force) { Req r {}; r.kind = 1; r.a = arm; r.b = force; push(r); }
void x40fc_reset_nav(void) { Req r {}; r.kind = 2; push(r); }
}
