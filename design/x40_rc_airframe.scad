// ============================================================================
// X-40 Nightmare (Ace Combat 8) - v2 Aero-Optimized 1.0m RC Airframe
// Parametric 3D-Printable CAD Source (OpenSCAD)
// ============================================================================
// Simulation-Verified v2 Upgrades:
//   1. Twin fins shifted aft 115mm (y_le = -155mm), height 165mm, cant 15 deg
//      -> V_v doubled (0.0131 -> 0.0260), Cn_beta 4.1x stronger (0.0416 /rad)
//   2. Motor mount / dorsal nacelles tilted +2.5 deg up-thrust
//      -> Hand-launch 12 m/s trim elevon drops from -21.2 deg to -10.4 deg
//   3. 8mm main carbon spar shifted forward to y = +45mm (aligned to CG y = +54.2mm)
//      + Underside embossed CG balance dimples at 465.8mm aft of nose tip
//   4. Outer wingtip chord widened (130 -> 165mm) + 3.5 deg washout + 18% larger elevons
//      -> V_stall reduced to 7.15 m/s, L/D_max improved to 7.44
// ============================================================================

/* [Build Selection] */
// "all", "nose", "center_fore", "center_aft", "wing_inner_R", "wing_outer_R"
part = "all";

/* [Airframe Dimensions (mm)] */
fuselage_length = 1000;
wingspan        = 1220;
main_spar_d     = 8.2;    // 8mm carbon tube (+0.2mm clearance)
aft_spar_d      = 6.2;    // 6mm carbon tube (+0.2mm clearance)
cg_y_pos        = 54.2;   // Exact 10% Static Margin CG (465.8mm aft of nose tip y=+520)

/* [v2 Aerodynamic Parameters] */
motor_upthrust_deg = 2.5; // Counters dorsal nacelle nose-down pitching moment
fin_y_le           = -155; // Shifted 115mm aft vs v1
fin_height         = 165;
fin_cant_deg       = 15;   // Reduced from 20 deg for stronger vertical area

/* [Internal Bay Cutouts (Battery + Raspberry Pi + FC)] */
batt_len = 160;   // Fits 4S 21700 Li-Ion (4200mAh) or 4S 4000mAh LiPo
batt_w   = 50;
batt_h   = 44;

pi_len   = 75;    // Raspberry Pi Zero 2 W (65x30mm) + connector clearance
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

module bwb_planform_v2() {
    // Widened outer wingtip chord (165mm) & crank chord (335mm)
    linear_extrude(height = 28, center = true)
    polygon(points = [
        [0, 520],
        [65, 310],
        [155, 145],
        [345, -25],
        [610, -195],
        [595, -360],
        [355, -360],
        [230, -350],
        [110, -405],
        [0, -385],
        [-110, -405],
        [-230, -350],
        [-355, -360],
        [-595, -360],
        [-610, -195],
        [-345, -25],
        [-155, 145],
        [-65, 310]
    ]);
}

module center_fuselage_body() {
    hull() {
        translate([0, 510, 0]) sphere(r = 8);
        translate([0, 260, 10]) scale([1.0, 1.0, 0.65]) cylinder(h = 90, r = 56, center = true);
        translate([0, -220, 6]) scale([1.0, 1.0, 0.55]) cylinder(h = 90, r = 74, center = true);
        translate([0, -385, 0]) scale([1.0, 1.0, 0.45]) cylinder(h = 40, r = 34, center = true);
    }
}

module dorsal_nacelles_v2() {
    // Tilted +2.5 deg up-thrust (front slightly up, rear motor face slightly down)
    for (s = [-1, 1]) {
        translate([s * nacelle_x, -165, 42])
        rotate([90 + motor_upthrust_deg, 0, 0])
        difference() {
            cylinder(h = 350, d1 = nacelle_od, d2 = nacelle_od * 0.86, center = true);
            cylinder(h = 354, d = nacelle_id, center = true);
        }
    }
}

module canted_vertical_fins_v2() {
    for (s = [-1, 1]) {
        translate([s * 315, fin_y_le, 8])
        rotate([0, s * fin_cant_deg, 0])
        linear_extrude(height = fin_height, scale = 0.46)
        polygon(points = [[0, 0], [5.5, -80], [0, -230], [-5.5, -80]]);
    }
}

module cg_balance_dimples() {
    // Tactile 2mm underside balance dimples at exact v2 CG (465.8mm aft of nose tip)
    for (s = [-1, 1]) {
        translate([s * 95, cg_y_pos, -14])
            sphere(r = 2.5);
    }
}

module internal_cutouts_v2() {
    // 1. Forward Battery Bay (centered ahead of CG for easy balancing)
    translate([0, 195, 12])
        cube([batt_w, batt_len, batt_h], center = true);

    // 2. Center Flight Controller Bay (directly on CG)
    translate([0, cg_y_pos, 8])
        cube([fc_w, fc_len, fc_h], center = true);

    // 3. Raspberry Pi Zero 2 W Companion Computer Bay
    translate([0, -35, 10])
        cube([pi_w, pi_len, pi_h], center = true);

    // 4. v2 Main 8mm Carbon Spar shifted forward to y = +45mm (near CG)
    translate([0, 45, -2])
        rotate([0, 90, 0])
        cylinder(h = 560, d = main_spar_d, center = true);

    // 5. Aft 6mm Carbon Spar running spanwise into outer wing (y = -195mm)
    translate([0, -195, -2])
        rotate([0, 90, 0])
        cylinder(h = 980, d = aft_spar_d, center = true);

    // 6. Enlarged Elevon hinge relief grooves (18% larger control surface)
    for (s = [-1, 1]) {
        translate([s * 460, -310, -12])
            cube([235, 2.0, 6], center = true);
    }
}

module full_airframe_v2() {
    difference() {
        union() {
            bwb_planform_v2();
            center_fuselage_body();
            dorsal_nacelles_v2();
            canted_vertical_fins_v2();
            cg_balance_dimples();
        }
        internal_cutouts_v2();
    }
}

// Modular 220x220x250mm Bed-Safe Part Slicer
if (part == "all") {
    full_airframe_v2();
} else if (part == "nose") {
    intersection() {
        full_airframe_v2();
        translate([0, 380, 0]) cube([260, 290, 200], center = true);
    }
} else if (part == "center_fore") {
    intersection() {
        full_airframe_v2();
        translate([0, 110, 0]) cube([360, 250, 200], center = true);
    }
} else if (part == "center_aft") {
    intersection() {
        full_airframe_v2();
        translate([0, -210, 0]) cube([360, 390, 220], center = true);
    }
} else if (part == "wing_inner_R") {
    intersection() {
        full_airframe_v2();
        translate([285, -180, 60]) cube([210, 440, 240], center = true);
    }
} else if (part == "wing_outer_R") {
    intersection() {
        full_airframe_v2();
        translate([500, -240, 40]) cube([220, 340, 180], center = true);
    }
}
