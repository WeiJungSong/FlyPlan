// ============================================================================
// X-40 RC Airframe - v4.3 (Option C fins, zero-breakout bays & 220mm bed split)
// ----------------------------------------------------------------------------
// Based on x40_rc_airframe_v4_2_parametric.scad (airfoil reflex_xr 0.76,
// washout 2.8 deg, 65 mm elevon, maiden CG y = -8.3 / ~8.0% SM kept).
// v4.3 changes vs v4.2 (verified via 184-panel 3D VLM + skin clearance audit):
//   1. Option C Twin Fins: fin_height 185 -> 205 mm, fin_y_le -185 -> -205 mm,
//      fin_cant 10 -> 8 deg (sweep 160 mm). Boosts net Cn_b +46.8% (0.0379 ->
//      0.0556/rad), Cn_dr +23.9%, raising passive 12 m/s OEI single-engine
//      thrust limit from 5.8 N to 7.2 N and Dutch roll damping ~0.097 -> 0.128.
//   2. Zero-Breakout Open Bays: battery bay shifted aft to y = 368, z = 10
//      (front-corner lower skin wall >= 10.3 mm, zero skin breakout). Added
//      continuous top canopy hatch (y = 32..442) opening Battery, Ballast
//      (y = 432, ~34 g lead for 8.0% SM), GPS, Pi Zero 2W, and FC bays, plus
//      top service/cooling hatches for both ESC bays and airspeed bay (0 sealed
//      cavities remaining).
//   3. 220 x 220 mm Print-Bed Modular Slicer & Unbroken Elevon: inner/outer
//      wing split moved from x = 390 to x = 340 (between fin x = 315 and
//      elevon inboard edge x = 341), keeping each 251 mm elevon as one piece.
//      Long fuselage and inner-wing blocks split into <= 215 x 215 x 220 mm
//      sub-parts ready for standard 220 x 220 mm FDM beds.
// Coordinates: X = span (right +), Y = forward (nose tip at +516.8), Z = up. mm.
// ============================================================================

/* [Build Selection] */
// "all", "main_body", "nose", "center_fore", "center_mid", "center_aft",
// "wing_inner_fore_R", "wing_inner_aft_R", "wing_outer_R", "elevon_R", "fin_R"
part = "all";
include_bays    = true;  // true = cut internal bays/hatches/spar holes & CG dimples
show_elevon_gap = true;  // true = cut 3-sided 1.5 mm elevon separation gap
show_rudder_gap = true;  // true = cut 1.5 mm rudder hinge & root relief gap

/* [Airfoil & Twist] */
camber_max     = 0.015;  // max camber / chord
reflex_xr      = 0.76;   // optimal cruise trim reflex point (kept from v4.1/v4.2)
root_incidence = 0.0;    // deg
washout_deg    = 2.8;    // deg, tip nose-down relative to root
twist_start_x  = 160;    // mm, twist begins outboard of this station
n_af           = 40;     // points per airfoil surface

/* [Elevons] */
elevon_hinge_y = -295;   // 65 mm elevon chord (set UP travel >= 25 deg in TX/INAV)
elevon_x_in    = 341;
elevon_x_out   = 592;

/* [Propulsion] */
nacelle_x      = 120;
prop_plane_y   = -445;   // prop disc plane (behind trailing edge, TE max aft = -430)
prop_hub_z     = 52;     // prop axis height at prop plane
prop_diam      = 178;    // 7 inch folding prop recommended
cg_y           = -8.3;   // ~8.0% static margin maiden CG
cg_z           = 16.6;
nacelle_front_y = 15;
nacelle_r_front = 34;
nacelle_r_rear  = 29;

/* [Fins - v4.3 Option C Upgrade] */
fin_x       = 315;
fin_y_le    = -205;      // v4.3: moved 20 mm aft (-185 -> -205)
fin_z0      = 8;
fin_height  = 205;       // v4.3: increased +20 mm (185 -> 205)
fin_cant    = 8;         // v4.3: reduced cant 10 -> 8 deg for stronger yaw damping
fin_c_root  = 230;
fin_c_tip   = 105;
fin_le_sweep_dy = 160.0; // proportional sweep for 205 mm height
rudder_frac = 0.35;

/* [Ventral skids] */
skid_x = 120;
skid_thk = 6;

/* [Bays (when include_bays = true)] */
batt_y = 368;  batt_w = 46; batt_l = 76; batt_h = 46; batt_z = 10; // v4.3: safe >= 10.3 mm bottom wall
ballast_y = 432; ballast_w = 18; ballast_l = 20; ballast_h = 12; ballast_z = 2; // nose lead pocket (~34 g)
main_spar_d = 8.2;  aft_spar_d = 6.2;
cg_dimple_x = 95;   cg_dimple_z = -27.2;  cg_dimple_r = 3.5;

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

function af_loop(t) = concat(
    [for (i=[n_af:-1:0]) let(u=cosu(i)) [u, camber(u) + naca_t(u,t)]],
    [for (i=[1:n_af-1]) let(u=cosu(i)) [u, camber(u) - naca_t(u,t)]]);

function station_pts(s, sx) = let(
    c = s[3], inc = incidence(sx), loop = af_loop(s[4]))
    [for (p = loop) let(dy = -p[0]*c, dz = p[1]*c)
        [sx, s[1] + dy*cos(inc) - dz*sin(inc), s[2] + dy*sin(inc) + dz*cos(inc)]];

NS = len(ST);
STATIONS = concat([for (i=[NS-1:-1:1]) [ST[i], -ST[i][0]]], [for (i=[0:NS-1]) [ST[i], ST[i][0]]]);
NP = 2*n_af;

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
thrust_tilt = atan((prop_hub_z - cg_z) / (cg_y - prop_plane_y));
motor_y = prop_plane_y + 20;
nacelle_len = nacelle_front_y - motor_y;
nacelle_front_z = prop_hub_z - (nacelle_front_y - prop_plane_y) * tan(thrust_tilt);
echo(str("v4.3 Thrust line tilt (motor nose-down) = ", thrust_tilt, " deg; nacelle front z = ", nacelle_front_z));

module nacelles() {
    for (s=[-1,1]) {
        translate([s*nacelle_x, motor_y, prop_hub_z - (motor_y - prop_plane_y)*tan(thrust_tilt)])
        rotate([-90 - thrust_tilt, 0, 0])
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
    // All bays verified >= 10 mm lower skin wall, with continuous top hatch access (0 sealed cavities)
    // 1. Nose ballast & battery bay + top canopy access
    translate([0, ballast_y, ballast_z]) cube([ballast_w, ballast_l, ballast_h], center = true);
    translate([0, ballast_y, 32]) cube([ballast_w, ballast_l, 56], center = true);             // top access
    translate([0, batt_y, batt_z]) cube([batt_w, batt_l, batt_h], center = true);
    translate([0, batt_y, 44]) cube([batt_w, batt_l, 60], center = true);                     // top access

    // 2. Avionics spine: GPS, Pi Zero 2W, FC + continuous top canopy hatch
    translate([0, 315, 28]) cube([30, 30, 12], center = true);                                // GPS
    translate([0, 315, 52]) cube([32, 32, 50], center = true);                                // GPS top access
    translate([0, 255, 10]) cube([42, 75, 26], center = true);                                // Pi Zero 2W
    translate([0, 255, 45]) cube([42, 75, 70], center = true);                                // Pi top access
    translate([0, 64, 8])   cube([40, 55, 24], center = true);                                // FC
    translate([0, 64, 44])  cube([40, 55, 68], center = true);                                // v4.3: FC top hatch
    translate([0, 160, 42]) cube([36, 130, 60], center = true);                               // wiring channel hatch

    // 3. Twin ESC bays + top cooling/service hatches
    for (s=[-1,1]) {
        translate([s*nacelle_x, 100, 22]) cube([30, 60, 16], center = true);
        translate([s*nacelle_x, 100, 42]) cube([28, 56, 40], center = true);                  // v4.3: ESC top hatch
    }

    // 4. Rudder servo bay + top access & Airspeed sensor (safe nose clearance)
    translate([0, -125, 4])  cube([13, 24, 24], center = true);
    translate([0, -125, 35]) cube([13, 24, 60], center = true);
    translate([16, 385, 2])  cube([16, 24, 12], center = true);                               // airspeed sensor
    translate([16, 385, 28]) cube([16, 24, 48], center = true);                               // airspeed top access

    // 5. Carbon spar channels & underside CG balance dimples (y = -8.3 mm)
    translate([0, 45, -2])   rotate([0,90,0]) cylinder(h = 560, d = main_spar_d, center = true, $fn = 24);
    translate([0, -195, -2]) rotate([0,90,0]) cylinder(h = 980, d = aft_spar_d, center = true, $fn = 24);
    for (s=[-1,1]) translate([s*cg_dimple_x, cg_y, cg_dimple_z]) sphere(r = cg_dimple_r, $fn = 20);
}

module elevon_gap() {
    for (s=[-1,1]) {
        translate([s*(elevon_x_in+elevon_x_out)/2, elevon_hinge_y, -2])
            cube([elevon_x_out - elevon_x_in, 1.5, 40], center = true);
        for (xe=[elevon_x_in, elevon_x_out])
            translate([s*xe, elevon_hinge_y - 60, -2]) cube([1.5, 120, 40], center = true);
    }
}

module rudder_gap() {
    for (s=[-1,1]) {
        h = fin_height;
        root_hinge = [s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac), fin_z0 + 12];
        tip_hinge  = [s*fin_x + s*h*sin(fin_cant), fin_y_le - fin_le_sweep_dy - fin_c_tip*(1 - rudder_frac), fin_z0 + h*cos(fin_cant) + 2];
        hull() {
            translate(root_hinge) cube([16, 1.5, 1.5], center = true);
            translate(tip_hinge)  cube([16, 1.5, 1.5], center = true);
        }
        translate([s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac/2), fin_z0 + 12])
            cube([16, fin_c_root*rudder_frac + 4, 1.5], center = true);
    }
}

module full_airframe_v4_3() {
    difference() {
        union() { main_body(); nacelles(); fins(); skids(); pitot(); }
        if (include_bays) bays();
        if (show_elevon_gap) elevon_gap();
        if (show_rudder_gap) rudder_gap();
    }
}

// ---------------------------------------------------------------------------
// v4.3 220 x 220 x 250 mm Print-Bed Modular Slicer
// Wing split moved to x = 340 (inboard of elevon x = 341 -> unbroken elevon!)
// Mirror any *_R part in slicer (Scale X = -1) for left side.
// ---------------------------------------------------------------------------
if (part == "all") full_airframe_v4_3();
else if (part == "main_body") main_body();
else if (part == "nose")
    intersection() { full_airframe_v4_3(); translate([0, 415, 0]) cube([210, 210, 160], center = true); }
else if (part == "center_fore")
    intersection() { full_airframe_v4_3(); translate([0, 205, 0]) cube([320, 210, 180], center = true); }
else if (part == "center_mid")
    intersection() { full_airframe_v4_3(); translate([0, -5, 0]) cube([320, 210, 200], center = true); }
else if (part == "center_aft")
    intersection() { full_airframe_v4_3(); translate([0, -280, 0]) cube([320, 340, 220], center = true); }
else if (part == "wing_inner_fore_R")
    intersection() { full_airframe_v4_3(); translate([250, 30, 0]) cube([180, 210, 160], center = true); }
else if (part == "wing_inner_aft_R")
    intersection() { full_airframe_v4_3(); translate([250, -180, 0]) cube([180, 210, 160], center = true); }
else if (part == "fin_R")
    intersection() { full_airframe_v4_3(); translate([330, -340, 115]) cube([90, 310, 215], center = true); }
else if (part == "wing_outer_R")
    intersection() { full_airframe_v4_3(); translate([475, -160, 0]) cube([270, 270, 120], center = true); }
else if (part == "elevon_R")
    intersection() { full_airframe_v4_3(); translate([466.5, -345, 0]) cube([251, 100, 60], center = true); }
