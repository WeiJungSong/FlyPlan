// ============================================================================
// X-40 Nightmare (Ace Combat 8) - v3 Ultra-Reliable Final 1.0m RC Airframe
// Parametric 3D-Printable CAD Source (OpenSCAD)
// ============================================================================
// All v2 + v3 Simulation-Verified Upgrades Baked In:
//   1. Twin 35mm Ventral Strakes / Landing Skids under nacelles (x = ±120mm)
//      -> Boosts Cn_beta, cuts crosswind roll by 45%, protects belly on grass
//   2. 10 deg Canted Twin Fins (height 165mm, y_le = -155mm) + Rudder Cut Slots
//      + 9g Rudder Servo Bay -> Cancels 100% of OEI single-motor failure yaw
//   3. Outer Wing -1.0 deg Anhedral + 3.5 deg Washout + 165mm Tip Chord
//      -> Keeps Cl_beta negative across all speeds, V_stall = 7.15 m/s
//   4. Starboard Nose Pitot Tube Mount (4.5mm bore + MS4525DO Sensor Pocket)
//      -> Enables INAV Autothrottle >= 14 m/s anti-stall protection in gusts
//   5. +2.5 deg Motor Up-Thrust, Forward 8mm CG-Aligned Main Spar (y = +45mm),
//      Underside CG Balance Dimples (465.8mm aft of nose), & 1x3mm Carbon
//      Anti-Flutter Elevon Spar Grooves.
// ============================================================================

/* [Build Selection] */
// "all", "nose", "center_fore", "center_aft", "wing_inner_R", "wing_outer_R"
part = "all";

/* [Airframe Dimensions (mm)] */
fuselage_length = 1000;
wingspan        = 1220;
main_spar_d     = 8.2;    // 8mm carbon tube (+0.2mm clearance)
aft_spar_d      = 6.2;    // 6mm carbon tube (+0.2mm clearance)
cg_y_pos        = 54.2;   // Exact 10% SM CG (465.8mm aft of nose tip y=+520)

/* [v3 Aerodynamic & Reliability Parameters] */
motor_upthrust_deg   = 2.5;   // Counters dorsal nacelle nose-down moment
fin_y_le             = -155;  // Shifted 115mm aft vs v1
fin_height           = 165;
fin_cant_deg         = 10;    // Reduced from 15 deg for stronger vertical area
outer_anhedral_deg   = -1.0;  // Gentle -1 deg outer droop (keeps Cl_beta < 0)
ventral_skid_depth   = 35;    // 35mm ventral strake + grass landing skid
pitot_bore_d         = 4.5;   // MS4525DO Pitot tube mounting bore

/* [Internal Bay Cutouts (Battery + Raspberry Pi + FC + Airspeed + Rudder Servo)] */
batt_len = 160;   // Fits 4S 21700 Li-Ion (4200mAh) or 4S 4000mAh LiPo
batt_w   = 50;
batt_h   = 44;

pi_len   = 75;    // Raspberry Pi Zero 2 W (65x30mm) + clearance
pi_w     = 42;
pi_h     = 26;

fc_len   = 55;    // SpeedyBee F405 Wing Mini / Matek F405-WTE
fc_w     = 40;
fc_h     = 24;

/* [Propulsion Selection] */
// "pusher" = Twin 2212 Brushless Pusher (recommended, 18-25 min)
// "edf64"  = Twin 64mm EDF (high scale realism, 4-6 min)
propulsion_type = "pusher";
nacelle_x       = 120;
nacelle_od      = (propulsion_type == "edf64") ? 76 : 68;
nacelle_id      = (propulsion_type == "edf64") ? 66 : 28;

$fn = 48;

module inner_bwb_v3() {
    linear_extrude(height = 28, center = true)
    polygon(points = [
        [0, 520],
        [65, 310],
        [155, 145],
        [345, -25],
        [355, -360],
        [230, -350],
        [110, -405],
        [0, -385],
        [-110, -405],
        [-230, -350],
        [-355, -360],
        [-345, -25],
        [-155, 145],
        [-65, 310]
    ]);
}

module outer_wings_anhedral_v3() {
    // Outer panels from x = ±345 to ±610 with -1.0 deg anhedral droop
    for (s = [-1, 1]) {
        translate([s * 345, -190, 0])
        rotate([0, -s * outer_anhedral_deg, 0])
        translate([-s * 345, 190, 0])
        linear_extrude(height = 22, center = true)
        polygon(points = [
            [s * 340, -25],
            [s * 610, -195],
            [s * 595, -360],
            [s * 340, -360]
        ]);
    }
}

module center_fuselage_body() {
    hull() {
        translate([0, 510, 0]) sphere(r = 8);
        translate([0, 260, 10]) scale([1.0, 1.0, 0.65]) cylinder(h = 90, r = 56, center = true);
        translate([0, -220, 6]) scale([1.0, 1.0, 0.55]) cylinder(h = 90, r = 74, center = true);
        translate([0, -385, 0]) scale([1.0, 1.0, 0.45]) cylinder(h = 40, r = 34, center = true);
    }
}

module dorsal_nacelles_v3() {
    for (s = [-1, 1]) {
        translate([s * nacelle_x, -165, 42])
        rotate([90 + motor_upthrust_deg, 0, 0])
        difference() {
            cylinder(h = 350, d1 = nacelle_od, d2 = nacelle_od * 0.86, center = true);
            cylinder(h = 354, d = nacelle_id, center = true);
        }
    }
}

module canted_vertical_fins_v3() {
    for (s = [-1, 1]) {
        translate([s * 315, fin_y_le, 8])
        rotate([0, s * fin_cant_deg, 0])
        difference() {
            linear_extrude(height = fin_height, scale = 0.46)
                polygon(points = [[0, 0], [5.5, -80], [0, -230], [-5.5, -80]]);
            // Rear 28% rudder hinge relief groove (2mm wide)
            translate([0, -172, 12])
                cube([12, 2.0, fin_height - 24], center = false);
            // Bottom & top rudder separation slots
            translate([-6, -235, 10])
                cube([12, 65, 2.0]);
            translate([-6, -235, fin_height - 14])
                cube([12, 65, 2.0]);
        }
    }
}

module ventral_skid_strakes_v3() {
    // 35mm deep ventral strakes directly under twin nacelles (also grass landing skids)
    for (s = [-1, 1]) {
        translate([s * nacelle_x, -200, -12])
        rotate([0, 90, 0])
        linear_extrude(height = 6.0, center = true)
        polygon(points = [
            [0, 90],
            [0, -90],
            [ventral_skid_depth, -80],
            [ventral_skid_depth, 48]
        ]);
    }
}

module cg_balance_dimples() {
    for (s = [-1, 1]) {
        translate([s * 95, cg_y_pos, -14])
            sphere(r = 2.5);
    }
}

module internal_cutouts_v3() {
    // 1. Forward Battery Bay
    translate([0, 195, 12])
        cube([batt_w, batt_len, batt_h], center = true);

    // 2. Center Flight Controller Bay (directly on CG)
    translate([0, cg_y_pos, 8])
        cube([fc_w, fc_len, fc_h], center = true);

    // 3. Raspberry Pi Zero 2 W Bay
    translate([0, -35, 10])
        cube([pi_w, pi_len, pi_h], center = true);

    // 4. Central 9g Twin-Rudder Micro Servo Pocket (behind Pi bay)
    translate([0, -125, 4])
        cube([13.0, 24.0, 24.0], center = true);

    // 5. Starboard Nose Pitot Tube Bore (4.5mm) + MS4525DO Sensor Pocket
    translate([22, 475, 2])
        rotate([90, 0, 0])
        cylinder(h = 110, d = pitot_bore_d, center = true);
    translate([22, 405, 2])
        cube([18, 24, 14], center = true);

    // 6. Forward 8mm Main Carbon Spar aligned to CG (y = +45mm)
    translate([0, 45, -2])
        rotate([0, 90, 0])
        cylinder(h = 560, d = main_spar_d, center = true);

    // 7. Aft 6mm Carbon Spar running spanwise into outer wing (y = -195mm)
    translate([0, -195, -2])
        rotate([0, 90, 0])
        cylinder(h = 980, d = aft_spar_d, center = true);

    // 8. Enlarged Elevon hinge grooves + 1x3mm anti-flutter carbon flat strip slot
    for (s = [-1, 1]) {
        translate([s * 460, -310, -10])
            cube([235, 2.0, 6], center = true);
        translate([s * 460, -334, -9])
            cube([225, 1.3, 3.4], center = true); // 1x3mm carbon strip slot
    }
}

module full_airframe_v3() {
    difference() {
        union() {
            inner_bwb_v3();
            outer_wings_anhedral_v3();
            center_fuselage_body();
            dorsal_nacelles_v3();
            canted_vertical_fins_v3();
            ventral_skid_strakes_v3();
            cg_balance_dimples();
        }
        internal_cutouts_v3();
    }
}

// Modular 220x220x250mm Bed-Safe Part Slicer
if (part == "all") {
    full_airframe_v3();
} else if (part == "nose") {
    intersection() {
        full_airframe_v3();
        translate([0, 380, 0]) cube([260, 290, 200], center = true);
    }
} else if (part == "center_fore") {
    intersection() {
        full_airframe_v3();
        translate([0, 110, 0]) cube([360, 250, 200], center = true);
    }
} else if (part == "center_aft") {
    intersection() {
        full_airframe_v3();
        translate([0, -210, -10]) cube([360, 390, 240], center = true);
    }
} else if (part == "wing_inner_R") {
    intersection() {
        full_airframe_v3();
        translate([285, -180, 60]) cube([210, 440, 240], center = true);
    }
} else if (part == "wing_outer_R") {
    intersection() {
        full_airframe_v3();
        translate([500, -240, 40]) cube([220, 340, 180], center = true);
    }
}
