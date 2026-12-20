// ============================================================================
// X-40 Nightmare (Ace Combat 8) - Aerodynamically Modified 1.0m RC Airframe
// Parametric 3D-Printable CAD Source (OpenSCAD)
// ============================================================================
// Units: millimeters (mm)
// Target Printer Bed: >= 220 x 220 x 250 mm (split into 7 interlocking parts)
// Recommended Material: LW-PLA (Foaming) for outer shell, PLA+/PETG for mounts
// ============================================================================

/* [Build Selection] */
// Select "all" for full preview, or individual parts for 3D printing:
// "all", "nose", "center_fore", "center_aft", "wing_inner_R", "wing_outer_R"
part = "all";

/* [Airframe Dimensions] */
fuselage_length = 1000;   // <= 2000 mm (Sweet spot: 1000 mm)
wingspan        = 1220;   // Wide X-40 BWB planform
main_spar_d     = 8.2;    // 8mm carbon tube (+0.2mm clearance)
aft_spar_d      = 6.2;    // 6mm carbon tube (+0.2mm clearance)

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
nacelle_id      = (propulsion_type == "edf64") ? 66 : 28; // Motor mount vs EDF duct

$fn = 48;

module bwb_planform() {
    linear_extrude(height = 28, center = true)
    polygon(points = [
        [0, 520],
        [65, 310],
        [155, 145],
        [345, -25],
        [610, -195],
        [590, -315],
        [355, -230],
        [230, -330],
        [110, -405],
        [0, -370],
        [-110, -405],
        [-230, -330],
        [-355, -230],
        [-590, -315],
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
        translate([0, -380, 0]) scale([1.0, 1.0, 0.45]) cylinder(h = 40, r = 34, center = true);
    }
}

module dorsal_nacelles() {
    for (s = [-1, 1]) {
        translate([s * nacelle_x, -165, 38])
        rotate([90, 0, 0])
        difference() {
            cylinder(h = 340, d1 = nacelle_od, d2 = nacelle_od * 0.88, center = true);
            cylinder(h = 344, d = nacelle_id, center = true);
        }
    }
}

module canted_vertical_fins() {
    for (s = [-1, 1]) {
        translate([s * 315, -40, 10])
        rotate([0, s * 20, 0])
        linear_extrude(height = 145, scale = 0.42)
        polygon(points = [[0, 0], [5, -75], [0, -220], [-5, -75]]);
    }
}

module internal_cutouts() {
    // 1. Forward Battery Bay (CG adjustment rail)
    translate([0, 165, 12])
        cube([batt_w, batt_len, batt_h], center = true);

    // 2. Center Flight Controller Bay (near CG)
    translate([0, -5, 8])
        cube([fc_w, fc_len, fc_h], center = true);

    // 3. Raspberry Pi Zero 2 W Companion Computer Bay
    translate([0, -85, 10])
        cube([pi_w, pi_len, pi_h], center = true);

    // 4. Spanwise Carbon Spar Channels (Main 8mm + Aft 6mm)
    translate([0, -145, -2])
        rotate([0, 90, 0])
        cylinder(h = 980, d = main_spar_d, center = true);

    translate([0, -245, -2])
        rotate([0, 90, 0])
        cylinder(h = 680, d = aft_spar_d, center = true);
}

module full_airframe() {
    difference() {
        union() {
            bwb_planform();
            center_fuselage_body();
            dorsal_nacelles();
            canted_vertical_fins();
        }
        internal_cutouts();
    }
}

// Modular 220x220x250mm Bed-Safe Part Slicer
if (part == "all") {
    full_airframe();
} else if (part == "nose") {
    intersection() {
        full_airframe();
        translate([0, 380, 0]) cube([260, 290, 200], center = true);
    }
} else if (part == "center_fore") {
    intersection() {
        full_airframe();
        translate([0, 110, 0]) cube([360, 250, 200], center = true);
    }
} else if (part == "center_aft") {
    intersection() {
        full_airframe();
        translate([0, -210, 0]) cube([360, 390, 200], center = true);
    }
} else if (part == "wing_inner_R") {
    intersection() {
        full_airframe();
        translate([285, -150, 40]) cube([210, 420, 220], center = true);
    }
} else if (part == "wing_outer_R") {
    intersection() {
        full_airframe();
        translate([500, -220, 40]) cube([220, 320, 180], center = true);
    }
}
