// ============================================================================
// X-40 RC Airframe - v4.2 (control & print-readiness fix) - Parametric OpenSCAD
// ----------------------------------------------------------------------------
// Based on x40_rc_airframe_v4_1_parametric.scad (airfoil reflex_xr 0.76,
// washout 2.8 deg, maiden CG y = -8.3 kept).
// v4.2 changes vs v4.1 (VLM + NeuralFoil + 6-DOF linear modes, same pipeline
// as the v4 / v4.1 reports). Outer mold and aerodynamics are identical to v4.1.
//   1. Elevons are now free: spanwise end cuts at x = elevon_x_in / x_out
//      (v4 / v4.1 gap module only cut the hinge line).
//   2. Pi Zero bay and rudder servo bay open through the top skin
//      (v4 / v4.1 bays were sealed internal cavities).
//   3. Nose ballast pocket (opens into battery bay): v4.1 natural CG is
//      y = -13.35; the maiden CG y = -8.3 needs ~14 g lead at y = 446.
//      Moving FC / Pi 10 mm forward (v4.1) moves the CG only 0.18 mm.
//   4. Notes corrected: static margin at y = -8.3 is 8.0% (v4.1 said 8.5%).
//   5. Setup: set elevon UP travel to >= 25 deg. At stall onset (7.25 m/s)
//      trim needs -17.7 deg; 25 deg leaves 7.3 deg for flare/pitch control.
// Simulated and rejected for v4.2 (see report):
//   - washout 3.2 / 3.5 / 4.0 deg: stall-onset elevon only 0.2-0.6 deg
//     smaller, 14 m/s cruise drag +0.6% to +2.2%.
//   - 80 mm elevon (hinge y -280): roll +9%, drag -2%, but outer-wing load at
//     stall onset 0.84 -> 0.89 cl/clmax (less tip-stall margin).
// Coordinates: X = span (right +), Y = forward (nose tip at +516.8), Z = up. mm.
// ============================================================================

/* [Build Selection] */
// "all", "main_body", "nose", "center_fore", "center_aft", "wing_inner_R", "wing_outer_R"
part = "all";
include_bays    = true;  // true = cut internal bays/spar holes & CG dimples (print-ready)
show_elevon_gap = true;  // true = cut 1.5 mm elevon hinge gap
show_rudder_gap = true;  // true = cut 1.5 mm rudder hinge gap (35% chord on twin fins)

/* [Airfoil & Twist] */
camber_max     = 0.015;  // max camber / chord
reflex_xr      = 0.76;   // v4.1: tuned from 0.70 -> 0.76 to reduce cruise trim drag
root_incidence = 0.0;    // deg
washout_deg    = 2.8;    // deg, tip nose-down relative to root (v4.1: tuned from 4.0 -> 2.8)
twist_start_x  = 160;    // mm, twist begins outboard of this station
n_af           = 40;     // points per airfoil surface

/* [Elevons] */
elevon_hinge_y = -295;   // 65 mm elevon chord (80 mm tested in v4.2, rejected: less tip-stall margin)
elevon_x_in    = 341;
elevon_x_out   = 592;

/* [Propulsion] */
nacelle_x      = 120;
prop_plane_y   = -445;   // prop disc plane (behind trailing edge, TE max aft = -430)
prop_hub_z     = 52;     // prop axis height at prop plane
prop_diam      = 178;    // 7 inch folding prop recommended
cg_y           = -8.3;   // v4.1: 8.5% static margin maiden CG (v4 was -13.6 / 7.5% SM)
cg_z           = 16.6;
nacelle_front_y = 15;
nacelle_r_front = 34;
nacelle_r_rear  = 29;

/* [Fins] */
fin_x       = 315;
fin_y_le    = -185;
fin_z0      = 8;
fin_height  = 185;
fin_cant    = 10;
fin_c_root  = 230;
fin_c_tip   = 105;
fin_le_sweep_dy = 144.4;  // LE moves aft by this much from root to tip
rudder_frac = 0.35;

/* [Ventral skids] */
skid_x = 120;
skid_thk = 6;

/* [Bays (when include_bays = true)] */
batt_y = 400;  batt_w = 46; batt_l = 76; batt_h = 46;   // 4S1P 21700 2x2 pack (safe nose skin clearance)
main_spar_d = 8.2;  aft_spar_d = 6.2;
ballast_y = 446; ballast_w = 18; ballast_l = 20; ballast_h = 12;   // v4.2: ~14 g lead pocket, opens into battery bay
cg_dimple_x = 95;   cg_dimple_z = -27.2;  cg_dimple_r = 3.5;  // lower belly skin at x=95, y=-8.3 is z=-26.56 mm

// ---------------------------------------------------------------------------
// Planform stations: [x, LE_y, LE_z, chord, t/c]
ST = [
[0, 516.8, 0.00, 917.2, 0.1147],
[40, 390.8, 0.00, 809.2, 0.1119],
[80, 282.5, 0.00, 710.0, 0.1091],
[120, 209.2, 0.00, 630.0, 0.1070],
[160, 140.5, 0.04, 554.1, 0.1046],
[200, 104.7, 0.35, 506.7, 0.1038],
[240, 68.9, 0.65, 459.3, 0.1029],
[280, 33.1, 0.96, 412.0, 0.1018],
[320, -2.6, 1.27, 364.6, 0.1005],
[345, -25.0, 1.50, 335.0, 0.1000],
[370, -41.1, 1.13, 318.9, 0.0992],
[400, -60.3, 0.73, 299.7, 0.0985],
[430, -79.6, 0.33, 280.4, 0.0977],
[460, -98.8, -0.08, 261.1, 0.0970],
[490, -118.1, -0.48, 241.8, 0.0963],
[520, -137.3, -0.88, 222.6, 0.0953],
[550, -156.6, -1.28, 203.3, 0.0942],
[580, -175.8, -1.70, 184.0, 0.0932],
[600, -188.7, -1.95, 171.2, 0.0923],
[608, -193.8, -2.06, 166.1, 0.0921]
];
X_TIP = 608;

// ---------------------------------------------------------------------------
function naca_t(u, t) = 5*t*(0.2969*sqrt(u) - 0.1260*u - 0.3516*u*u + 0.2843*u*u*u - 0.1036*u*u*u*u);
function cam_raw(u, xr) = u*(1-u)*(xr-u);
function cam_max(xr) = max([for (i=[0:200]) cam_raw(i/200, xr)]);
function camber(u) = camber_max * cam_raw(u, reflex_xr) / cam_max(reflex_xr);
function cosu(i) = (1 - cos(180*i/n_af))/2;
function incidence(x) = root_incidence - washout_deg * min(1, max(0, (abs(x)-twist_start_x)/(X_TIP-twist_start_x)));

// airfoil loop in local (u = 0 LE .. 1 TE, z/c): upper TE->LE, lower LE->TE
function af_loop(t) = concat(
    [for (i=[n_af:-1:0]) let(u=cosu(i)) [u, camber(u) + naca_t(u,t)]],
    [for (i=[1:n_af-1]) let(u=cosu(i)) [u, camber(u) - naca_t(u,t)]]);

// 3D points of one station (sx = signed span position)
function station_pts(s, sx) = let(
    c = s[3], inc = incidence(sx), loop = af_loop(s[4]))
    [for (p = loop) let(dy = -p[0]*c, dz = p[1]*c)
        [sx, s[1] + dy*cos(inc) - dz*sin(inc), s[2] + dy*sin(inc) + dz*cos(inc)]];

NS = len(ST);
STATIONS = concat([for (i=[NS-1:-1:1]) [ST[i], -ST[i][0]]], [for (i=[0:NS-1]) [ST[i], ST[i][0]]]);
NP = 2*n_af;  // points per loop

module main_body() {
    pts = [for (k=[0:len(STATIONS)-1]) each station_pts(STATIONS[k][0], STATIONS[k][1])];
    nst = len(STATIONS);
    side = [for (k=[0:nst-2]) for (j=[0:NP-1])
              let(a=k*NP+j, b=k*NP+(j+1)%NP, c2=(k+1)*NP+(j+1)%NP, d=(k+1)*NP+j) [a, d, c2, b]];
    cap0 = [[for (j=[0:NP-1]) j]];
    cap1 = [[for (j=[NP-1:-1:0]) (nst-1)*NP + j]];
    polyhedron(points = pts, faces = concat(side, cap0, cap1), convexity = 6);
}

// ---------------------------------------------------------------------------
// Thrust axis: from prop hub through CG
thrust_tilt = atan((prop_hub_z - cg_z) / (cg_y - prop_plane_y));   // deg, motor nose-down
motor_y = prop_plane_y + 20;
nacelle_len = nacelle_front_y - motor_y;
nacelle_front_z = prop_hub_z - (nacelle_front_y - prop_plane_y) * tan(thrust_tilt);
echo(str("v4.2 Thrust line tilt (motor nose-down) = ", thrust_tilt, " deg; nacelle front z = ", nacelle_front_z));

module nacelles() {
    for (s=[-1,1]) {
        translate([s*nacelle_x, motor_y, prop_hub_z - (motor_y - prop_plane_y)*tan(thrust_tilt)])
        rotate([-90 - thrust_tilt, 0, 0])   // local +z -> forward and down
        union() {
            cylinder(h = nacelle_len, r1 = nacelle_r_rear, r2 = nacelle_r_front, $fn = 40);
            translate([0,0,nacelle_len]) scale([1,1,1.6]) sphere(r = nacelle_r_front, $fn = 40);
            translate([0,0,-12]) cylinder(h = 12, r1 = 16, r2 = nacelle_r_rear, $fn = 40);
        }
    }
}

module fins() {
    for (s=[-1,1]) {
        h = fin_height;
        root = [s*fin_x, fin_y_le, fin_z0];
        tipd = [s*h*sin(fin_cant), -fin_le_sweep_dy, h*cos(fin_cant)];
        hull() {
            for (p = [[0,0], [-fin_c_root*0.35, 4.5], [-fin_c_root*0.35, -4.5], [-fin_c_root, 0]])
                translate(root + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
            for (p = [[0,0], [-fin_c_tip*0.35, 2.75], [-fin_c_tip*0.35, -2.75], [-fin_c_tip, 0]])
                translate(root + tipd + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
        }
    }
}

module skids() {
    for (s=[-1,1])
        translate([s*skid_x, 0, 0]) rotate([90,0,90])
        linear_extrude(height = skid_thk, center = true)
        polygon([[-110,-12], [-330,-12], [-320,-47], [-170,-47], [-152,-47]]);
}

module pitot() {
    translate([22, 430, 2]) rotate([-90,0,0]) cylinder(h = 75, d = 6, $fn = 16);
}

module bays() {
    translate([0, batt_y, 6]) cube([batt_w, batt_l, batt_h], center = true);      // battery (nose)
    translate([0, 64, 8]) cube([40, 55, 24], center = true);                       // FC (+10 mm fwd for 8.5% SM)
    translate([0, 290, 10]) cube([42, 75, 26], center = true);                     // Pi Zero 2W
    translate([0, 290, 45]) cube([42, 75, 70], center = true);                     // v4.2: Pi bay access through top skin
    translate([0, 330, 28]) cube([30, 30, 12], center = true);                     // GPS
    for (s=[-1,1]) translate([s*nacelle_x, 100, 22]) cube([30, 60, 16], center = true); // ESCs
    translate([0, -125, 4]) cube([13, 24, 24], center = true);                     // rudder servo
    translate([0, -125, 35]) cube([13, 24, 60], center = true);                    // v4.2: servo bay access through top skin
    translate([0, ballast_y, 4]) cube([ballast_w, ballast_l, ballast_h], center = true); // v4.2: nose ballast pocket
    translate([22, 405, 2]) cube([18, 24, 14], center = true);                     // airspeed sensor
    translate([0, 45, -2]) rotate([0,90,0]) cylinder(h = 560, d = main_spar_d, center = true, $fn = 24);
    translate([0, -195, -2]) rotate([0,90,0]) cylinder(h = 980, d = aft_spar_d, center = true, $fn = 24);
    // Underside CG balance dimples at 8.5% SM (y = cg_y = -8.3 mm)
    for (s=[-1,1]) translate([s*cg_dimple_x, cg_y, cg_dimple_z]) sphere(r = cg_dimple_r, $fn = 20);
}

module elevon_gap() {
    for (s=[-1,1]) {
        // hinge line
        translate([s*(elevon_x_in+elevon_x_out)/2, elevon_hinge_y, -2])
            cube([elevon_x_out - elevon_x_in, 1.5, 40], center = true);
        // v4.2: spanwise end cuts from hinge line to beyond trailing edge (frees the elevon)
        for (xe=[elevon_x_in, elevon_x_out])
            translate([s*xe, elevon_hinge_y - 60, -2]) cube([1.5, 120, 40], center = true);
    }
}

module rudder_gap() {
    // 1.5 mm hinge separation slot along 35% chord rudder hinge line on both canted fins
    for (s=[-1,1]) {
        h = fin_height;
        root_hinge = [s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac), fin_z0 + 12];
        tip_hinge  = [s*fin_x + s*h*sin(fin_cant), fin_y_le - fin_le_sweep_dy - fin_c_tip*(1 - rudder_frac), fin_z0 + h*cos(fin_cant) + 2];
        hull() {
            translate(root_hinge) cube([16, 1.5, 1.5], center = true);
            translate(tip_hinge)  cube([16, 1.5, 1.5], center = true);
        }
        // Horizontal root relief cut so rudder clears fin base cleanly
        translate([s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac/2), fin_z0 + 12])
            cube([16, fin_c_root*rudder_frac + 4, 1.5], center = true);
    }
}

module full_airframe_v4_2() {
    difference() {
        union() { main_body(); nacelles(); fins(); skids(); pitot(); }
        if (include_bays) bays();
        if (show_elevon_gap) elevon_gap();
        if (show_rudder_gap) rudder_gap();
    }
}

// Modular part slicer (boxes extended aft for v4.2 nacelle tails and fins)
if (part == "all") full_airframe_v4_2();
else if (part == "main_body") main_body();
else if (part == "nose")         intersection() { full_airframe_v4_2(); translate([0, 380, 0]) cube([260, 290, 200], center = true); }
else if (part == "center_fore")  intersection() { full_airframe_v4_2(); translate([0, 110, 0]) cube([360, 250, 240], center = true); }
else if (part == "center_aft")   intersection() { full_airframe_v4_2(); translate([0, -245, 0]) cube([360, 460, 260], center = true); }
else if (part == "wing_inner_R") intersection() { full_airframe_v4_2(); translate([285, -205, 80]) cube([210, 490, 300], center = true); }
else if (part == "wing_outer_R") intersection() { full_airframe_v4_2(); translate([500, -240, 40]) cube([220, 340, 180], center = true); }
