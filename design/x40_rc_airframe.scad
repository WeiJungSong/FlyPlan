// ============================================================================
// X-40 RC Airframe - v4.7 (verified fixes on top of v4.6)
// Parametric OpenSCAD source.  Coordinates: X = span (right +),
// Y = forward (nose tip at +516.8), Z = up.  Units: mm.
// ----------------------------------------------------------------------------
// Based on x40_rc_airframe_v4_6_parametric.scad. Aerodynamic outer mold unchanged.
// Kept from v4.6 (checked and confirmed): 5 x 1.5 mm magnets on 7 mm ledges,
// cover_t 2.5 mm, C1..C5 split at 298/78/-142/-362 + rudder servo at y = -120,
// aft spar 1100 mm (x = +-550, 3.6 mm min wall), M3 heat-set insert holes,
// printable motor firewall disc.
// v4.7 changes:
//   1. The part selector called full_airframe_v4_4(), which v4.6 had renamed,
//      so part = "all", "elevon_R", "rudder_R", "fin_R" rendered nothing.
//      Module renamed full_airframe_v4_7() and every call updated.
//   2. Front tongue tabs removed. In v4.6 each receiver slot started 2 mm
//      ahead of the hatch opening (5 of 6 were sealed voids), the tab overlapped
//      1.5 mm of airframe (44.5 mm3 per top cover), and the servo-hatch slot cut
//      into the front magnet pocket. The 5 x 1.5 mm magnets carry the load alone.
//   3. Rudder Bowden channels: smooth curve (65 points, min bend radius 66.9 mm,
//      max 5.2 deg between 6 mm samples) in a 3.8 mm bore for the 3.2 mm tube.
//      v4.6 used 7 straight segments with 23.6 / 26.9 deg sharp corners in a
//      3.2 mm (= tube OD) bore. Starts at servo-horn height (z 17) heading aft,
//      exits the top skin at (+-297, -326) aimed at the rudder horn (+-305, -368, 26).
//   4. Motor firewall sits on the full nacelle face; the face moved 2 mm
//      forward (y = -411) so the prop plane stays at -445. v4.6's 30 mm recess
//      in the 32 mm face left a 1.0 mm rim.
// ============================================================================

/* [Build Selection] */
// "all" (print-ready assembly), "outer" (aero outer mold), "main_body",
// center parts "C1".."C5", right-side parts "I1_R".."I4_R", "M1_R", "M2_R",
// "T1_R", "T2_R", "elevon_R", "fin_R", "rudder_R",
// covers "cover_nose", "cover_avionics", "cover_fc", "cover_esc_R",
// "cover_servo", "cover_elevon_servo_R", "motor_firewall".  Mirror *_R parts (X = -1) for left.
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
motor_stack     = 32;     // v4.5: mount face -> prop plane (2212 can + prop adapter)
motor_bolt_a    = 16;     // v4.5: cross-mount hole spacing (check against your motor)
motor_bolt_b    = 19;
motor_bolt_d    = 4.2;    // v4.6: M3 brass heat-set insert pocket (set 2.6 for direct M3 tap into PETG)
firewall_t      = 2.0;    // v4.7: PETG/G10 firewall plate on the nacelle face (face moved forward by firewall_t)
motor_center_d  = 8;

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
eservo_x = 420; eservo_y = -228; eservo_w = 32; eservo_l = 34; eservo_h = 13; eservo_z = 1.5;   // v4.5: 9 g servo on its side, shaft outboard
eservo_shaft_y = -233;   // horn slot centre in bottom cover
rudder_tube_d = 3.2;      // Bowden outer tube OD
rudder_tube_bore = 3.8;   // v4.7: channel bore (0.3 mm radial clearance on the curve)
main_spar_d = 8.2;  aft_spar_d = 6.2;
main_spar_len = 460;  aft_spar_len = 1100;  aft_spar_z = 1;   // v4.6: aft spar extended 980 -> 1100 mm (x=+-550) across M/T wingtip seam x=500
rudder_servo_y = -120; // v4.6: shifted 5 mm forward so rear magnet clears C3/C4 split at y=-142
cg_dimple_x = 95;   cg_dimple_z = -27.2;  cg_dimple_r = 3.5;

/* [Hatch covers] */
cover_t     = 2.5;   // v4.6: 2.5 mm cover leaves 0.9 mm outer skin over 1.6 mm deep 5x1.5 mm magnet pockets
// ledge widths are set per hatch in HATCHES (3 mm; 7 mm on the sides that carry 5x1.5 mm magnets)
magnet_d    = 5.2;   // v4.6: 5 x 1.5 mm N35/N52 disc magnets, pocket diameter
magnet_t    = 1.6;   // pocket depth (airframe ledge and cover underside)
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
motor_face_y = prop_plane_y + motor_stack + firewall_t;   // v4.7: nacelle face; firewall + motor behind it, prop plane stays at prop_plane_y
motor_y = motor_face_y + 12;                 // start of nacelle cylinder (tail cone from face to here)
nacelle_len = nacelle_front_y - motor_y;
nacelle_front_z = prop_hub_z - (nacelle_front_y - prop_plane_y) * tan(thrust_tilt);
echo(str("v4.7 Thrust line tilt (motor nose-down) = ", thrust_tilt, " deg; nacelle front z = ", nacelle_front_z));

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
HATCHES = [   // [x, y, w, l, z_floor, side, name, ledge_x, ledge_y]  (v4.6: 7 mm ledge for 5x1.5 mm magnets)
  [0,       406,   46, 128,  25,  1, "nose",            7, 3],   // canopy: battery + airspeed + ballast (y 342..470)
  [0,       274.25, 42, 113.5, 20, 1, "avionics",       7, 3],   // Pi Zero 2W + GPS + VTX/UBEC
  [0,       64,    40, 55,   16,  1, "fc",              7, 3],
  [ nacelle_x, 100, 30, 60,  26,  1, "esc_R",           7, 3],
  [-nacelle_x, 100, 30, 60,  26,  1, "esc_L",           7, 3],
  [0, rudder_servo_y, 13, 24, 12, 1, "servo",           3, 7],
  [ eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_R", 7, 3],
  [-eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_L", 7, 3]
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
        intersection() { skin_band(h[5], h[4]); prism(h[0], h[1], h[2] + 2*h[7], h[3] + 2*h[8]); }
    }
}

module cover(name) {
    for (h = HATCHES) if (h[6] == name)
        union() {
            difference() {
                intersection() { skin_band(h[5], h[4]);
                    prism(h[0], h[1], h[2] + 2*h[7] - 2*cover_clear, h[3] + 2*h[8] - 2*cover_clear); }
                // v4.6: 5 x 1.5 mm magnet pockets on cover underside (leave 0.9 mm outer skin)
                intersection() { depth_band(h[5], cover_t - magnet_t, cover_t + 0.5); magnet_columns(h[5]); }
                // ESC cover cooling slots (2 inlet, 2 outlet)
                if (name == "esc_R" || name == "esc_L")
                    for (dy = [-24, -19, 19, 24]) translate([h[0], h[1] + dy, 0]) cube([18, 2.5, 600], center = true);
                // elevon servo horn slot (servo shaft outboard)
                if (name == "elevon_servo_R" || name == "elevon_servo_L")
                    translate([h[0] + sign(h[0])*13, eservo_shaft_y, 0]) cube([4, 20, 600], center = true);
            }
        }
}

function axis_z(y) = prop_hub_z - (y - prop_plane_y)*tan(thrust_tilt);
module motor_mount_holes(s) {
    translate([s*nacelle_x, motor_y, axis_z(motor_y)]) rotate([-90 - thrust_tilt, 0, 0]) translate([0, 0, -13]) {
        // v4.7: firewall sits on the full face (no recess); M3 heat-set insert pockets 8.5 mm deep
        for (p = [[motor_bolt_a/2, 0], [-motor_bolt_a/2, 0], [0, motor_bolt_b/2], [0, -motor_bolt_b/2]])
            translate([p[0], p[1], 0]) cylinder(h = 1 + 8.5, d = motor_bolt_d, $fn = 20);
        cylinder(h = 1 + 7, d = motor_center_d, $fn = 24);
    }
}
module motor_firewall_disc() {
    // Printable 2.0 mm PETG/ABS/CF-Nylon heat-insulating firewall (print 2x, M3 clearance holes)
    difference() {
        cylinder(h = firewall_t, d = 29.4, $fn = 40);
        for (p = [[motor_bolt_a/2, 0], [-motor_bolt_a/2, 0], [0, motor_bolt_b/2], [0, -motor_bolt_b/2]])
            translate([p[0], p[1], -1]) cylinder(h = firewall_t + 2, d = 3.3, $fn = 18);
        translate([0, 0, -1]) cylinder(h = firewall_t + 2, d = motor_center_d, $fn = 24);
    }
}

// v4.6: 5 x 1.5 mm magnet spots [x, y, side(1 top / -1 bottom)] centred on 7 mm ledges (0.9 mm wall each side)
MAGNETS = [
  [ 26.5, 360, 1], [-26.5, 360, 1], [ 26.5, 405, 1], [-26.5, 405, 1],      // nose canopy (4x)
  [ 24.5, 240, 1], [-24.5, 240, 1], [ 24.5, 312, 1], [-24.5, 312, 1],      // avionics (4x, upgraded from 2x)
  [ 23.5,  55, 1], [-23.5,  55, 1],                                         // FC (2x)
  [ 101.5, 82, 1], [ 138.5, 82, 1], [ 101.5, 118, 1], [ 138.5, 118, 1],    // ESC_R (4x)
  [-101.5, 82, 1], [-138.5, 82, 1], [-101.5, 118, 1], [-138.5, 118, 1],    // ESC_L (4x)
  [0, rudder_servo_y - 15.5, 1], [0, rudder_servo_y + 15.5, 1],            // rudder servo (clears C3/C4 y=-142 by 3.9 mm)
  [ 400.5, eservo_y, -1], [ 439.5, eservo_y, -1], [-400.5, eservo_y, -1], [-439.5, eservo_y, -1]  // elevon servo (bottom)
];
// band between depth a and b below the top (s=1) or above the bottom (s=-1) surface
module depth_band(s, a, b) { difference() { translate([0, 0, -s*a]) outer(); translate([0, 0, -s*b]) outer(); } }
module magnet_columns(s, shift = [0,0,0]) {
    for (m = MAGNETS) if (m[2] == s) translate([m[0], m[1], -300] + shift) cylinder(h = 600, d = magnet_d, $fn = 20);
}
module magnet_pockets_airframe() {
    for (s = [1, -1]) intersection() { depth_band(s, cover_t, cover_t + magnet_t); magnet_columns(s); }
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
    translate([0, rudder_servo_y, 4]) cube([13, 24, 24], center = true);
    // elevon servos (bottom access)
    for (s = [-1,1]) translate([s*eservo_x, eservo_y, eservo_z]) cube([eservo_w, eservo_l, eservo_h], center = true);

    // internal wiring tunnels (closed top)
    translate([0, 221, 6]) cube([16, 262, 10], center = true);            // FC -> avionics -> nose
    translate([0, -33, 4]) cube([12, 162, 10], center = true);            // rudder servo -> FC
    for (s = [-1,1]) {
        // elevon servo -> rudder servo bay, routed over the aft spar (v4.4 tunnel ran through it)
        hull() { translate([s*eservo_x, eservo_y, eservo_z + 1.5]) sphere(d = 7, $fn = 12);
                 translate([s*286, -195, 11]) sphere(d = 7, $fn = 12); }
        hull() { translate([s*286, -195, 11]) sphere(d = 7, $fn = 12);
                 translate([0, rudder_servo_y, 2]) sphere(d = 7, $fn = 12); }
        hull() { translate([s*nacelle_x, 64, 10]) sphere(d = 8, $fn = 12);
                 translate([s*20, 64, 10]) sphere(d = 8, $fn = 12); }      // ESC -> FC
        // motor wires: ESC bay -> nacelle front -> along thrust axis to motor
        hull() { translate([s*nacelle_x, 85, 20]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12); }
        hull() { translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, motor_face_y - 1, axis_z(motor_face_y - 1)]) sphere(d = motor_wire_d, $fn = 12); }
    }
    // v4.5: motor mount face holes (cross pattern) + centre hole
    for (s = [-1,1]) motor_mount_holes(s);
    // v4.7: smooth Bowden channels (min bend radius 66.9 mm), 3.8 mm bore for the 3.2 mm tube,
    // servo-horn height start heading aft, exit aimed at the rudder horn (+-305, -368, 26)
    BOWDEN_PTS = [
        [4.00, -132.00, 17.00], [4.17, -138.08, 17.00], [4.72, -144.14, 16.99], [5.68, -150.15, 16.97],
        [7.09, -156.07, 16.92], [8.98, -161.85, 16.85], [11.36, -167.45, 16.75], [14.23, -172.82, 16.62],
        [17.57, -177.90, 16.45], [21.35, -182.66, 16.25], [25.52, -187.08, 16.01], [30.03, -191.16, 15.73],
        [34.82, -194.90, 15.41], [39.84, -198.32, 15.06], [45.04, -201.45, 14.67], [50.40, -204.30, 14.26],
        [55.88, -206.91, 13.81], [61.46, -209.30, 13.33], [67.11, -211.49, 12.83], [72.83, -213.52, 12.31],
        [78.59, -215.39, 11.77], [84.40, -217.13, 11.22], [90.24, -218.76, 10.67], [96.10, -220.29, 10.10],
        [101.98, -221.74, 9.54], [107.89, -223.11, 8.98], [113.80, -224.43, 8.42], [119.73, -225.70, 7.88],
        [125.67, -226.93, 7.36], [131.61, -228.13, 6.85], [137.56, -229.31, 6.36], [143.52, -230.49, 5.90],
        [149.47, -231.66, 5.47], [155.43, -232.85, 5.08], [161.38, -234.05, 4.71], [167.33, -235.28, 4.38],
        [173.28, -236.55, 4.09], [179.22, -237.86, 3.84], [185.14, -239.23, 3.62], [191.05, -240.66, 3.44],
        [196.95, -242.17, 3.29], [202.82, -243.77, 3.18], [208.66, -245.47, 3.10], [214.47, -247.28, 3.05],
        [220.24, -249.23, 3.02], [225.96, -251.31, 3.00], [231.61, -253.55, 3.00], [237.20, -255.97, 3.00],
        [242.69, -258.59, 2.95], [248.08, -261.41, 2.82], [253.34, -264.47, 2.60], [258.44, -267.77, 2.30],
        [263.36, -271.34, 1.98], [268.07, -275.18, 1.67], [272.53, -279.31, 1.46], [276.72, -283.73, 1.40],
        [280.58, -288.42, 1.56], [284.10, -293.37, 2.00], [287.22, -298.53, 2.77], [289.95, -303.86, 3.86],
        [292.27, -309.31, 5.27], [294.20, -314.82, 6.96], [295.77, -320.39, 8.85], [297.00, -326.00, 10.86],
        [297.71, -329.70, 12.20]
    ];
    for (s = [-1,1]) for (i = [0:len(BOWDEN_PTS)-2]) {
        pA = [s*BOWDEN_PTS[i][0],   BOWDEN_PTS[i][1],   BOWDEN_PTS[i][2]];
        pB = [s*BOWDEN_PTS[i+1][0], BOWDEN_PTS[i+1][1], BOWDEN_PTS[i+1][2]];
        hull() { translate(pA) sphere(d = rudder_tube_bore, $fn = 16);
                 translate(pB) sphere(d = rudder_tube_bore, $fn = 16); }
    }
    // carbon spars, CG dimples
    translate([0, 45, -2])   rotate([0,90,0]) cylinder(h = main_spar_len, d = main_spar_d, center = true, $fn = 24);
    translate([0, -195, aft_spar_z]) rotate([0,90,0]) cylinder(h = aft_spar_len, d = aft_spar_d, center = true, $fn = 24);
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
module full_airframe_v4_7() {
    difference() {
        outer();
        if (include_bays) { bays(); hatch_cuts(); magnet_pockets_airframe(); }
        if (show_elevon_gap) elevon_cuts();
        if (show_rudder_gap) rudder_cuts();
    }
}
module body_core() {   // airframe minus control surfaces and fin skins
    difference() {
        full_airframe_v4_7();
        for (s = [-1,1]) { elevon_region(s); rudder_region(s); fin_skin_region(s); }
    }
}

// ---------------------------------------------------------------------------
// v4.4 print split (220 x 220 x 250 mm bed). Grid cells: [name, x0, x1, y0, y1]
BIG = 800;
CELLS = [
  ["C1", -80,  80,  298,  BIG], ["C2", -80, 80,  78, 298], ["C3", -80, 80, -142, 78],
  ["C4", -80,  80, -362, -142], ["C5", -80, 80, -BIG, -362],
  ["I1_R", 80, 290,  222,  BIG], ["I2_R", 80, 290,    2, 222], ["I3_R", 80, 290, -218,    2], ["I4_R", 80, 290, -BIG, -218],  // I4 keeps motor + aft nacelle with the wing
  ["M1_R", 290, 500, -180, BIG], ["M2_R", 290, 500, -BIG, -180],
  ["T1_R", 500, BIG, -245, BIG], ["T2_R", 500, BIG, -BIG, -245]
];
module cell(c) { translate([c[1], c[3], -300]) cube([c[2] - c[1], c[4] - c[3], 600]); }

if (part == "all") full_airframe_v4_7();
else if (part == "outer") outer();
else if (part == "main_body") main_body();
else if (part == "elevon_R") intersection() { full_airframe_v4_7(); elevon_region(1); }
else if (part == "rudder_R") intersection() { full_airframe_v4_7(); rudder_region(1); }
else if (part == "fin_R")    intersection() { full_airframe_v4_7(); fin_skin_region(1); }
else if (part == "cover_nose")           cover("nose");
else if (part == "cover_avionics")       cover("avionics");
else if (part == "cover_fc")             cover("fc");
else if (part == "cover_esc_R")          cover("esc_R");
else if (part == "cover_servo")          cover("servo");
else if (part == "cover_elevon_servo_R") cover("elevon_servo_R");
else if (part == "motor_firewall")       motor_firewall_disc();
else for (c = CELLS) if (c[0] == part) intersection() { body_core(); cell(c); }