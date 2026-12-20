// ============================================================================
// X-40 RC Airframe - v4.4 (CG recovery, closed hatches, verified print split)
// Parametric OpenSCAD source.  Coordinates: X = span (right +),
// Y = forward (nose tip at +516.8), Z = up.  Units: mm.
// ----------------------------------------------------------------------------
// Based on x40_rc_airframe_v4_3_parametric.scad. Outer mold (airfoil, twist,
// planform, nacelles, Option C fins, skids) is unchanged from v4.3.
// v4.4 changes vs v4.3 (checked with VLM + NeuralFoil + 6-DOF modes, wall-
// thickness audit of every internal feature, control-surface swing tests and
// a part-split volume audit; see the v4.4 report):
//   1. Battery bay y 368 -> 380, z 10 -> 8: most-forward position keeping
//      >= 3 mm wall below the canopy floor. Natural CG y -24.6 -> -21.4;
//      maiden-CG (y = -8.3) ballast 47 g -> 36 g.
//   2. Ballast pocket (-5, 456): 12 x 22 x 14 mm = 3.7 cm3 (42 g solid lead).
//   3. Airspeed sensor bay moved to (8, 440): the v4.3 sensor bay sat inside
//      the battery bay volume.
//   4. Main spar 560 -> 460 mm: the v4.3 spar left the wing leading edge at
//      |x| > 255 mm. Aft spar z -2 -> +1 mm (bottom wall 0.6 -> 3.6 mm).
//   5. Separate hatches (min skin bridge 11 mm) replace the continuous
//      y = 37..442 top slot; 8 cover parts sit on 3 mm ledges. Internal wiring
//      tunnels replace the open wiring hatch.
//   6. Elevon servo bays (+-420, -232) with bottom covers and wire tunnels;
//      motor-wire bores from the ESC bays through both nacelles.
//   7. Elevon leading-edge bevel on a straight hinge axis: clear to 30 deg up /
//      20 deg down (v4.3 square cut touches at 12 deg up / 14 deg down).
//      Rudder (1.5 mm gap) swing-tested clear to +-30 deg.
//   8. Print split rebuilt: 22 part files (35 pieces with mirrored *_R parts),
//      all within 220 x 220 x 250 mm, part volumes sum to the airframe volume
//      (v4.3 split missed 420 cm3, duplicated 254 cm3, 5 of 9 parts too big).
// ============================================================================

/* [Build Selection] */
// "all" (print-ready assembly), "outer" (aero outer mold), "main_body",
// center parts "C1".."C5", right-side parts "I1_R".."I4_R", "M1_R", "M2_R",
// "T1_R", "T2_R", "elevon_R", "fin_R", "rudder_R",
// covers "cover_nose", "cover_avionics", "cover_fc", "cover_esc_R",
// "cover_servo", "cover_elevon_servo_R".  Mirror *_R parts (X = -1) for left.
part = "all";
include_bays    = true;  // bays, hatches, tunnels, spar channels, CG dimples
show_elevon_gap = true;  // 3-sided elevon gap + LE bevel
show_rudder_gap = true;  // rudder hinge gap + root relief

/* [Airfoil & Twist] */
camber_max     = 0.015;
reflex_xr      = 0.76;
root_incidence = 0.0;
washout_deg    = 2.8;
twist_start_x  = 160;
n_af           = 40;

/* [Elevons] */
elevon_hinge_y = -295;   // 65 mm elevon chord
elevon_x_in    = 341;
elevon_x_out   = 592;
elevon_gap     = 1.5;
elevon_up_max  = 30;     // bevel sized for this swing (set TX/INAV up travel 25 deg)
elevon_dn_max  = 20;
bevel_margin   = 3;      // deg

/* [Propulsion] */
nacelle_x      = 120;
prop_plane_y   = -445;
prop_hub_z     = 52;
prop_diam      = 178;    // 7 inch folding prop
cg_y           = -8.3;   // maiden CG (8.0% static margin)
cg_z           = 17.2;   // v4.4 mass model gives 16.9 at maiden CG (0.005 N m at full thrust)
nacelle_front_y = 15;
nacelle_r_front = 34;
nacelle_r_rear  = 29;
motor_wire_d    = 8;

/* [Fins - Option C] */
fin_x       = 315;
fin_y_le    = -205;
fin_z0      = 8;
fin_height  = 205;
fin_cant    = 8;
fin_c_root  = 230;
fin_c_tip   = 105;
fin_le_sweep_dy = 160.0;
rudder_frac = 0.35;
rudder_gap  = 1.5;       // swing-tested: no contact to +-30 deg

/* [Ventral skids] */
skid_x = 120;
skid_thk = 6;

/* [Bays] */
batt_y = 380;  batt_w = 46; batt_l = 76; batt_h = 46; batt_z = 8;    // most-forward bay with >= 3 mm walls
ballast_x = -5; ballast_y = 456; ballast_w = 12; ballast_l = 22; ballast_h = 14; ballast_z = 2;   // 3.7 cm3 = 42 g solid lead
aspd_x = 8;   aspd_y = 440;  aspd_w = 14; aspd_l = 24; aspd_h = 10; aspd_z = 2;
eservo_x = 420; eservo_y = -232; eservo_w = 32; eservo_l = 26; eservo_h = 14; eservo_z = 2;
main_spar_d = 8.2;  aft_spar_d = 6.2;
main_spar_len = 460;  aft_spar_z = 1;   // v4.4: spar was 560 long (broke out of LE at x>255), aft spar z -2 -> 1 (0.6 -> 3.6 mm wall)
cg_dimple_x = 95;   cg_dimple_z = -27.2;  cg_dimple_r = 3.5;

/* [Hatch covers] */
cover_t     = 2.0;   // cover thickness (vertical)
ledge_w     = 3.0;   // ledge width around each opening
cover_clear = 0.3;   // clearance per side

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
echo(str("v4.4 Thrust line tilt (motor nose-down) = ", thrust_tilt, " deg; nacelle front z = ", nacelle_front_z));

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

// ---------------------------------------------------------------------------
// Surface helpers (for hinge-axis placement)
function st_col(x, k) = lookup(abs(x), [for (r = ST) [r[0], r[k]]]);
function surf_z(x, y, sgn) = let(c = st_col(x,3), u = (st_col(x,1) - y)/c, t = st_col(x,4),
    inc = incidence(x), dz = (camber(u) + sgn*naca_t(u,t))*c, dy = -u*c)
    st_col(x,2) + dy*sin(inc) + dz*cos(inc);
function hinge_zc(x) = (surf_z(x, elevon_hinge_y, 1) + surf_z(x, elevon_hinge_y, -1))/2;
ZC_IN  = hinge_zc(elevon_x_in);
ZC_OUT = hinge_zc(elevon_x_out);
echo(str("Elevon hinge axis z: ", ZC_IN, " (x=", elevon_x_in, ") -> ", ZC_OUT, " (x=", elevon_x_out, ")"));

// ---------------------------------------------------------------------------
module outer() { union() { main_body(); nacelles(); fins(); skids(); pitot(); } }

// vertical prism through everything (footprint centered at [x, y])
module prism(x, y, w, l, z0 = -300, z1 = 300) { translate([x - w/2, y - l/2, z0]) cube([w, l, z1 - z0]); }

// Hatch list: [x, y, w, l, z_floor, top(1)/bottom(-1), name]
HATCHES = [
  [0,       406,   46, 128,  25,  1, "nose"],       // canopy: battery + airspeed + ballast (y 342..470)
  [0,       274.25, 42, 113.5, 20, 1, "avionics"],  // Pi Zero 2W + GPS
  [0,       64,    40, 55,   16,  1, "fc"],
  [ nacelle_x, 100, 30, 60,  26,  1, "esc_R"],
  [-nacelle_x, 100, 30, 60,  26,  1, "esc_L"],
  [0,      -125,   13, 24,   12,  1, "servo"],
  [ eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_R"],
  [-eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_L"]
];

// 2 mm skin band just inside the top (s=1) or bottom (s=-1) surface, limited to
// the hatch side of its floor plane
module skin_band(s, zf) {
    intersection() {
        difference() { outer(); translate([0, 0, -s*cover_t]) outer(); }
        translate([-700, -700, s > 0 ? zf : -300]) cube([1400, 1400, s > 0 ? 300 - zf : zf + 300]);
    }
}

module hatch_cuts() {
    for (h = HATCHES) {
        // opening through the skin
        if (h[5] > 0) prism(h[0], h[1], h[2], h[3], h[4], 300);
        else          prism(h[0], h[1], h[2], h[3], -300, h[4]);
        // ledge recess (cover seat)
        intersection() { skin_band(h[5], h[4]); prism(h[0], h[1], h[2] + 2*ledge_w, h[3] + 2*ledge_w); }
    }
}

module cover(name) {
    for (h = HATCHES) if (h[6] == name)
        intersection() { skin_band(h[5], h[4]);
            prism(h[0], h[1], h[2] + 2*ledge_w - 2*cover_clear, h[3] + 2*ledge_w - 2*cover_clear); }
}

module bays() {
    // nose: battery, ballast pocket, airspeed sensor (all open into the nose hatch)
    translate([0, batt_y, batt_z]) cube([batt_w, batt_l, batt_h], center = true);
    translate([ballast_x, ballast_y, ballast_z]) cube([ballast_w, ballast_l, ballast_h], center = true);
    translate([ballast_x, ballast_y, ballast_z + 20]) cube([ballast_w, ballast_l, 28], center = true);
    translate([aspd_x, aspd_y, aspd_z]) cube([aspd_w, aspd_l, aspd_h], center = true);
    translate([aspd_x, aspd_y, aspd_z + 18]) cube([aspd_w, aspd_l, 28], center = true);
    // avionics
    translate([0, 315, 28]) cube([30, 30, 12], center = true);       // GPS
    translate([0, 255, 10]) cube([42, 75, 26], center = true);       // Pi Zero 2W
    translate([0, 64, 8])   cube([40, 55, 24], center = true);       // FC
    // ESCs
    for (s = [-1,1]) translate([s*nacelle_x, 100, 22]) cube([30, 60, 16], center = true);
    // rudder servo
    translate([0, -125, 4]) cube([13, 24, 24], center = true);
    // elevon servos (bottom access)
    for (s = [-1,1]) translate([s*eservo_x, eservo_y, eservo_z]) cube([eservo_w, eservo_l, eservo_h], center = true);

    // internal wiring tunnels (closed top)
    translate([0, 221, 6]) cube([16, 262, 10], center = true);            // FC -> avionics -> nose
    translate([0, -36, 4]) cube([12, 168, 10], center = true);            // rudder servo -> FC
    for (s = [-1,1]) {
        hull() { translate([s*eservo_x, eservo_y, eservo_z]) sphere(d = 7, $fn = 12);
                 translate([0, -125, 0]) sphere(d = 7, $fn = 12); }        // elevon servo -> rudder servo bay
        hull() { translate([s*nacelle_x, 64, 10]) sphere(d = 8, $fn = 12);
                 translate([s*20, 64, 10]) sphere(d = 8, $fn = 12); }      // ESC -> FC
        // motor wires: ESC bay -> nacelle front -> along thrust axis to motor
        hull() { translate([s*nacelle_x, 85, 20]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12); }
        hull() { translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, motor_y + 2, prop_hub_z - (motor_y + 2 - prop_plane_y)*tan(thrust_tilt)]) sphere(d = motor_wire_d, $fn = 12); }
    }
    // carbon spars, CG dimples
    translate([0, 45, -2])   rotate([0,90,0]) cylinder(h = main_spar_len, d = main_spar_d, center = true, $fn = 24);
    translate([0, -195, aft_spar_z]) rotate([0,90,0]) cylinder(h = 980, d = aft_spar_d, center = true, $fn = 24);
    for (s = [-1,1]) translate([s*cg_dimple_x, cg_y, cg_dimple_z]) sphere(r = cg_dimple_r, $fn = 20);
}

// ---------------------------------------------------------------------------
// Elevon: 3-sided gap + leading-edge bevel (apex on straight hinge axis)
module elevon_cuts() {
    ye = elevon_hinge_y - elevon_gap/2;
    a_up = 90 - elevon_up_max - bevel_margin;
    a_dn = 90 - elevon_dn_max - bevel_margin;
    for (s = [-1,1]) {
        translate([s*(elevon_x_in + elevon_x_out)/2, elevon_hinge_y, 0])
            cube([elevon_x_out - elevon_x_in, elevon_gap, 80], center = true);
        for (xe = [elevon_x_in, elevon_x_out])
            translate([s*xe, elevon_hinge_y - 60, 0]) cube([elevon_gap, 120, 80], center = true);
        // bevel wedges (top & bottom) removed from the elevon nose
        for (k = [[a_up, 1], [a_dn, -1]]) hull() {
            for (xz = [[elevon_x_in - 1, ZC_IN], [elevon_x_out + 1, ZC_OUT]]) {
                translate([s*xz[0], ye, xz[1]]) cube([0.01, 0.01, 0.01], center = true);
                translate([s*xz[0], ye, xz[1] + k[1]*30]) cube([0.01, 0.01, 0.01], center = true);
                translate([s*xz[0], ye - 30/tan(k[0]), xz[1] + k[1]*30]) cube([0.01, 0.01, 0.01], center = true);
            }
        }
    }
}
module elevon_region(s) {
    translate([s > 0 ? elevon_x_in : -elevon_x_out, -700, -30]) cube([elevon_x_out - elevon_x_in, 700 + elevon_hinge_y, 70]);
}

// ---------------------------------------------------------------------------
// Rudder: hinge gap + root relief; rudder region = everything aft of the hinge plane
function root_hinge(s) = [s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac), fin_z0 + 12];
function tip_hinge(s)  = [s*fin_x + s*fin_height*sin(fin_cant), fin_y_le - fin_le_sweep_dy - fin_c_tip*(1 - rudder_frac), fin_z0 + fin_height*cos(fin_cant) + 2];
module rudder_cuts() {
    for (s = [-1,1]) {
        hull() { translate(root_hinge(s)) cube([16, rudder_gap, 1.5], center = true);
                 translate(tip_hinge(s))  cube([16, rudder_gap, 1.5], center = true); }
        translate([s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac/2), fin_z0 + 12])
            cube([16, fin_c_root*rudder_frac + 4, 1.5], center = true);
    }
}
module rudder_region(s) {   // forward face lies exactly on the hinge-slot center line
    d = tip_hinge(s) - root_hinge(s);
    hull() {
        translate(root_hinge(s) + [-20, -150, 0]) cube([40, 150, 0.01]);
        translate(root_hinge(s) + 1.1*d + [-20, -150, 0]) cube([40, 150, 0.01]);
    }
}
module fin_skin_region(s) {   // fin material standing outside the wing, excluding rudder
    difference() { intersection() { fins(); translate([s > 0 ? 0 : -700, -700, -300]) cube([700, 1400, 600]); }
                   main_body(); rudder_region(s); }
}

// ---------------------------------------------------------------------------
module full_airframe_v4_4() {
    difference() {
        outer();
        if (include_bays) { bays(); hatch_cuts(); }
        if (show_elevon_gap) elevon_cuts();
        if (show_rudder_gap) rudder_cuts();
    }
}
module body_core() {   // airframe minus control surfaces and fin skins
    difference() {
        full_airframe_v4_4();
        for (s = [-1,1]) { elevon_region(s); rudder_region(s); fin_skin_region(s); }
    }
}

// ---------------------------------------------------------------------------
// v4.4 print split (220 x 220 x 250 mm bed). Grid cells: [name, x0, x1, y0, y1]
BIG = 800;
CELLS = [
  ["C1", -80,  80,  300,  BIG], ["C2", -80, 80,  80, 300], ["C3", -80, 80, -140, 80],
  ["C4", -80,  80, -360, -140], ["C5", -80, 80, -BIG, -360],
  ["I1_R", 80, 290,  222,  BIG], ["I2_R", 80, 290,    2, 222], ["I3_R", 80, 290, -218,    2], ["I4_R", 80, 290, -BIG, -218],  // I4 keeps motor + aft nacelle with the wing
  ["M1_R", 290, 500, -180, BIG], ["M2_R", 290, 500, -BIG, -180],
  ["T1_R", 500, BIG, -245, BIG], ["T2_R", 500, BIG, -BIG, -245]
];
module cell(c) { translate([c[1], c[3], -300]) cube([c[2] - c[1], c[4] - c[3], 600]); }

if (part == "all") full_airframe_v4_4();
else if (part == "outer") outer();
else if (part == "main_body") main_body();
else if (part == "elevon_R") intersection() { full_airframe_v4_4(); elevon_region(1); }
else if (part == "rudder_R") intersection() { full_airframe_v4_4(); rudder_region(1); }
else if (part == "fin_R")    intersection() { full_airframe_v4_4(); fin_skin_region(1); }
else if (part == "cover_nose")           cover("nose");
else if (part == "cover_avionics")       cover("avionics");
else if (part == "cover_fc")             cover("fc");
else if (part == "cover_esc_R")          cover("esc_R");
else if (part == "cover_servo")          cover("servo");
else if (part == "cover_elevon_servo_R") cover("elevon_servo_R");
else for (c = CELLS) if (c[0] == part) intersection() { body_core(); cell(c); }
