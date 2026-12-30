/* In-process interface between the X-40 simulator and the embedded ArduPlane 4.7.3 firmware. */
#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#define X40FC_NCH 16
typedef struct {            /* what the simulated sensors see; the same quantities the SITL JSON interface carries */
    double  t;              /* s since power-on (end of this step) */
    float   gyro[3];        /* rad/s, body */
    float   accel[3];       /* m/s2, body, specific force */
    double  pos[3];         /* m, NED relative to the start location */
    float   quat[4];        /* body to NED */
    float   vel[3];         /* m/s NED */
    float   airspeed;       /* m/s, what the pitot measures */
    float   wind[2];        /* m/s N,E */
    float   batt_v, batt_a;
    float   rpm[2];
    int     rc_valid;       /* 0: link lost, receiver sends nothing */
    uint16_t rc[X40FC_NCH]; /* us, channels 1..16 */
    int     lq;             /* link quality reported by the receiver, % */
    float   rng;            /* m, height sensor TFmini-S looking down; < 0: no reading */
} X40FcIn;
/* called from the firmware thread once per physics step with the servo outputs (us); must fill *in; may block to pace the simulation */
typedef void (*x40fc_step_fn)(void *ctx, const uint16_t pwm[X40FC_NCH], X40FcIn *in);
typedef struct { const char *workdir, *defaults; double lat, lon, alt, hdg; int tcp_port; int wipe; } X40FcCfg;
/* runs the firmware; never returns until x40fc_stop() (call it on its own thread with >= 1 MB stack) */
void x40fc_run(const X40FcCfg *cfg, x40fc_step_fn fn, void *ctx);
void x40fc_stop(void);
/* everything below may be read from any thread; values are copies made on the firmware thread */
typedef struct {
    int mode, armed, flying, ekf_flags, gps_fix, gps_sats, fence_breached, fence_enabled, failsafe_short, failsafe_long, rc_fs, land_stage;
    float roll, pitch, yaw, nav_roll, nav_pitch, airspeed, groundspeed, climb, alt_rel, throttle, tgt_airspeed, tgt_alt, wind_n, wind_e, batt_v, batt_a, batt_mah, batt_pct, home_dist, home_brg, wp_dist;
    double lat, lon; uint32_t internal_err; uint32_t ms;
    char mode_name[16];
    int can_arm;            /* the pre-arm checks pass */
    int nav_resets;         /* number of completed x40fc_reset_nav() calls */
    int mode_reason;        /* why the present mode was entered: ArduPlane ModeReason (1 mode switch, 3 radio failsafe, 4 battery, 10 fence, 53 RTL / AUTOLAND / MANUAL switch) */
} X40FcState;
void x40fc_get(X40FcState *out);
/* STATUSTEXT queue: returns 1 and copies one message (severity 0..7) */
int  x40fc_pop_text(int *sev, char *buf, int n, double *t);
/* OSD character screen as sent to the DJI O4 (MSP DisplayPort grid) */
int  x40fc_osd(uint8_t *chars, int cap, int *cols, int *rows);
/* requests executed on the firmware thread between loops */
void x40fc_param_set(const char *name, float v);
int  x40fc_param_get(const char *name, float *v);
void x40fc_arm(int arm, int force);
void x40fc_set_origin(double lat, double lon, double alt, double hdg); /* only from inside the step function: position (0,0,0) is now here (another flying field) */
void x40fc_reset_nav(void);      /* the aircraft was carried back to the start point: restart the EKF there */
#ifdef __cplusplus
}
#endif
