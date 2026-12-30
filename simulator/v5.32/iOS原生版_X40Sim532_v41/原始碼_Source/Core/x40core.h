/* C interface of the X-40 simulator core (used by the Swift app, the command line tests and the verification runs). */
#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct X40Core X40Core;
typedef struct {            /* the transmitter (RadioMaster Pocket, EdgeTX model of v5.22) */
    float roll, pitch, yaw; /* -1..1, right / nose up / nose right positive */
    float throttle;         /* 0..1 */
    int sa_arm;             /* 0 up (disarm) 1 down */
    int sb_mode;            /* 0 FBWA 1 TAKEOFF 2 CRUISE */
    int sc_auto;            /* 0 none 1 RTL 2 AUTOLAND */
    int sd_manual;          /* 1 = MANUAL (half aileron / rudder rate) */
    int se_fence_off;       /* 1 = fence switched off by the pilot */
    int s1_knob;            /* -1 AutoTune (up to v5.26) 0 normal 1 GPS height */
    int se_brake;           /* v5.27: button SE held = reverse thrust on the ground */
} X40Radio;
typedef struct {
    float wind_speed, wind_dir;     /* mean wind at 10 m, m/s; direction it blows FROM, deg true */
    float turbulence;               /* intensity sigma_w / U, 0.14 = open terrain */
    float gust;                     /* slow gusts, fraction of the mean */
    float thermal;                  /* strength of thermals, m/s */
    float temp_c, pressure_hpa;     /* air density */
    float terrain_wake;             /* 1 = wakes of buildings, trees and embankments, 0 = off */
    uint32_t seed;
} X40Weather;
enum { X40_FAIL_MOTOR_L = 0, X40_FAIL_MOTOR_R, X40_FAIL_RC, X40_FAIL_GPS, X40_FAIL_PITOT, X40_FAIL_BARO, X40_FAIL_COMPASS, X40_FAIL_SERVO_INL, X40_FAIL_SERVO_OUTL, X40_FAIL_SERVO_INR, X40_FAIL_SERVO_OUTR, X40_FAIL_RUDDER, X40_FAIL_BATTERY, X40_FAIL_RUDDER_L /* v5.28: the left rudder has its own servo */, X40_FAIL_COUNT };
enum { X40_CRASH_NONE = 0, X40_CRASH_GROUND, X40_CRASH_BUILDING, X40_CRASH_TREE, X40_CRASH_WIRE, X40_CRASH_BRIDGE, X40_CRASH_WATER, X40_CRASH_STRUCTURE };
enum { X40_AS_CLEAR = 0, X40_AS_CAUTION = 1, X40_AS_WARNING = 2 };
enum { X40_ZONE_FIELD = 0, X40_ZONE_PROHIBITED = 1, X40_ZONE_HEIGHT = 2, X40_ZONE_CONDITION = 3 };
typedef struct {
    double t;                                   /* simulation time, s since power-on */
    double pos[3];                              /* E, N, altitude (m, field frame) of the CG */
    float  quat[4];                             /* body (x fwd, y right, z down) to NED */
    float  vel[3];                              /* N, E, D m/s */
    float  rate[3], euler[3];                   /* deg/s; roll pitch yaw deg */
    float  agl, height_home, airspeed, ias_sensor, groundspeed, climb, alpha, beta, nz, dist_home;
    float  elevon[4], rudder, steer;            /* deg: inner L, inner R, outer L, outer R; TE down positive */
    float  motor[2], rpm[2], thrust[2], volt, amp, soc, mah, stall, cl, cd;
    float  wind[3], wheel_force[3], wheel_travel[3], wheel_speed, turb;
    int    on_ground, crash, crash_part, gear_ok[3], broken, in_water;
    float  crash_speed;
    int    rc_link; float rssi_dbm, lq;
    int    ch[16];
    int    as_level, as_zone, as_reason;        /* airspace: level, index of the zone, reason (see X40_AR_*) */
    float  as_dist, as_limit;                   /* distance to the boundary (m), height limit (m AGL) */
    int    ready;                               /* start-up of the flight controller finished */
    float  cpu_load;
    int    fc_mode, armed; char mode_name[12];  /* flight mode at this moment (recorder) */
    float  range; int braking;                  /* height sensor, m (< 0: no reading); brake logic of the transmitter active */
    /* printed thin shell (simulator 4.0; all zero for aircraft without struct.json) */
    float  st_skin, st_rib;                     /* highest share of the strength of the printed walls / ribs at this moment, 1 = first cracks */
    float  st_pskin, st_prib, st_g, st_kt;      /* highest so far; wing load, g; strength left at this air temperature */
    int    st_ok, st_part, st_side, st_pp, st_ps;   /* part (x40_struct_part) and side (0 left, 1 right) of the highest load, now and so far */
    uint8_t st_map[2][24], st_pmap[2][24];      /* percent of strength of every part, left and right: now, highest so far */
    float  wire_set[2], steer_yield, rudder_l;  /* permanent travel of the main wheels, mm; nose wheel turned against its rod, deg; left rudder, deg */
    int    shell_crack;                         /* contact points (bits) where the shell has cracked on the ground */
    float  wheel_peak[3];                       /* highest load of the nose, left and right wheel in this landing (starts again after a second in the air), N */
} X40Snap;
enum { X40_AR_NONE = 0, X40_AR_HEIGHT, X40_AR_LEFT_FIELD, X40_AR_PROHIBITED, X40_AR_VLOS };
typedef struct { char name[96], rule[160]; int kind; float limit; int npt; const float *pts; /* E,N pairs */ } X40Zone;

typedef struct { char id[16], name[48]; float x0, x1, y0, y1; int pla; } X40StructPart;                        /* mm, one half of the aircraft */

X40Core *x40_create(void);
int  x40_struct_part(X40Core *, int i, X40StructPart *out); int x40_contact_name(X40Core *, int i, char *out, int cap); int x40_contact_pos(X40Core *, int i, float *xyz_mm);
void x40_destroy(X40Core *);
int  x40_load_aircraft(X40Core *, const char *dir, char *err, int errlen);
int  x40_load_field(X40Core *, const char *dir, char *err, int errlen);         /* dir == NULL: flat test field */
int  x40_start(X40Core *, const char *workdir, int start_index, int realtime, char *err, int errlen);
void x40_set_radio(X40Core *, const X40Radio *);
void x40_set_weather(X40Core *, const X40Weather *);
void x40_set_failure(X40Core *, int kind, int on, float value);
void x40_set_battery(X40Core *, float soc);
void x40_reset(X40Core *, int start_index);
void x40_pause(X40Core *, int paused);
void x40_set_rate(X40Core *, float rate);
double x40_now(X40Core *);                                                      /* simulation time that should be on screen now */
void x40_snapshot(X40Core *, double t, X40Snap *out);                           /* interpolated state at time t */
int  x40_zone_count(X40Core *); int x40_zone(X40Core *, int i, X40Zone *out);
float x40_ground(X40Core *, float e, float n); int x40_surface(X40Core *, float e, float n); float x40_top(X40Core *, float e, float n);
int  x40_design_set(X40Core *, const char *name, double value); int x40_design_get(X40Core *, const char *name, double *value);
/* crash: the airframe breaks into bodies (list, meshes and part names in break.json of the aircraft) */
enum { X40_ACT_CHECK = 1, X40_ACT_REPAIR = 2, X40_ACT_REPLACE = 3 };             /* printed part + REPLACE = print again */
enum { X40_WHY_PIECES = 1, X40_WHY_CRUSHED, X40_WHY_JOINT, X40_WHY_SHOCK, X40_WHY_BENT, X40_WHY_BROKEN, X40_WHY_HIT, X40_WHY_TORN_OFF, X40_WHY_CRACK, X40_WHY_GEARS, X40_WHY_WET };
typedef struct { int part, action, reason; float value, dist; } X40Damage;       /* value: pieces, mm, joints, g, deg, N; dist: m from the biggest piece */
int  x40_break_info(X40Core *, int *nbody, int *main_body, double *t0, double *length, int *finished);   /* 0: no crash; length grows while it is computed */
int  x40_break_pose(X40Core *, double since, float *out, int nbody);              /* 11 floats per body: E N up, quaternion w x y z (aircraft x right y fwd z up -> E N up), crush plane n d (aircraft axes) */
int  x40_break_report(X40Core *, X40Damage *out, int cap);
/* flight recorder: the last 120 s at 125 Hz since the start or the last reset; it stops at the crash */
int  x40_hist_info(X40Core *, double *t0, double *t1, int *crashed);               /* 0: nothing recorded; t0 = arming (or the oldest sample) */
int  x40_hist_get(X40Core *, double t, X40Snap *out);
int  x40_hist_path(X40Core *, double t0, double t1, float *out, int cap);          /* 4 floats per point: E N up t */
/* the aircraft stands on the bench (lift 0) or is held by hand: deg, m.  The autopilot, servos and motors keep running */
void x40_bench(X40Core *, int on, float roll, float pitch, float yaw, float lift);
int  x40_record(X40Core *, const char *csv_path);                               /* NULL stops */
#ifdef __cplusplus
}
#endif
