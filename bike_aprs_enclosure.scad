// Bike APRS Tracker Enclosure - parametric OpenSCAD model
// ============================================================
// Houses: LightAPRS 2.0 board, Adafruit USB/DC/Solar LiPo
// charger (ID 390), and a 1S LiPo battery. SMA antenna bulkhead
// and 2.1mm DC solar jack are cut into the BASE's side walls so
// disconnecting the lid never disturbs wiring. Lid is a cap that
// slides down over the base and is screwed through into 4
// heat-set-insert standoffs.
//
// PRINTING ON PLA (no PETG/ASA available):
//   - Use a light color (white/light grey) filament - it reflects
//     more solar heat than dark colors, relevant since this box
//     can sit in the sun on the bike.
//   - Note the SOLAR PANEL is detachable and is the only part that
//     needs direct sun - mount this box itself somewhere shadier
//     (under the rack, in a bag's shade) if you can, to reduce
//     heat-soak risk on the PLA.
//   - Print at >=3 perimeters / 30-40% infill for rigidity; PLA is
//     more brittle than PETG, so avoid thin unsupported features.
//
// VERIFY BEFORE PRINTING - placeholder dimensions below are
// estimates, not measured parts. Check against datasheets/calipers:
//   - batt_w / batt_d / batt_h  (depends on which LiPo you buy)
//   - board_top_clear           (GPS patch + DRA818 module height)
//   - charger_w/d/h             (Adafruit ID 390 actual footprint)
//   - sma_hole_d / dcjack_hole_d (your actual connector parts)
//   - insert_pilot_d             (your specific brass insert brand)
// ============================================================

$fn = 64;

// ---- fit & wall parameters ----
wall        = 2.4;   // base wall thickness
lid_wall    = 2.0;   // lid skirt thickness
fit_gap     = 0.4;   // clearance between base outer wall and lid inner skirt
corner_r    = 4;     // outer corner rounding radius
floor_t     = 2.4;   // base floor thickness
lid_top_t   = 2.4;   // lid top thickness
skirt_h     = 10;    // how far the lid skirt slides down over the base wall
gap         = 3;     // spacing between internal components

// ---- component footprints (VERIFY) ----
board_w = 55; board_d = 33; board_top_clear = 14; // LightAPRS 2.0 + antenna/radio module height
board_standoff_h = 4;

charger_w = 51; charger_d = 23; charger_h = 9;     // Adafruit ID 390 - VERIFY
charger_standoff_h = 2;

batt_w = 70; batt_d = 34; batt_h = 7;              // PLACEHOLDER - swap in your real LiPo's dims

// ---- panel cutouts (VERIFY) ----
sma_hole_d    = 9.5; // SMA bulkhead panel hole
dcjack_hole_d = 8.0; // 2.1mm DC barrel jack panel hole

// ---- fasteners ----
insert_pilot_d   = 4.0; // M3 heat-set insert pilot hole - VERIFY against your insert brand
insert_boss_d    = 8.0;
screw_clear_d    = 3.4; // M3 clearance
screw_head_d     = 6.0;
screw_head_depth = 1.8;

// ---- derived interior size ----
row1_w = board_w + gap + charger_w;
row1_d = max(board_d, charger_d);
interior_w = max(row1_w, batt_w);
interior_d = row1_d + gap + batt_d;

stack_h = max(board_standoff_h + board_top_clear,
              charger_standoff_h + charger_h,
              batt_h);
base_wall_h = stack_h + 3; // + wiring clearance

outer_w = interior_w + 2*wall;
outer_d = interior_d + 2*wall;

module rounded_rect(w, d, h, r) {
    hull() {
        for (x = [r, w - r])
            for (y = [r, d - r])
                translate([x, y, 0])
                    cylinder(r = r, h = h);
    }
}

module base() {
    difference() {
        rounded_rect(outer_w, outer_d, floor_t + base_wall_h, corner_r);
        translate([wall, wall, floor_t])
            rounded_rect(outer_w - 2*wall, outer_d - 2*wall, base_wall_h + 1, max(corner_r - wall, 0.1));

        // SMA bulkhead cutout - short side wall, centered, near top
        translate([outer_w, outer_d/2, floor_t + base_wall_h*0.6])
            rotate([0, 90, 0])
                cylinder(d = sma_hole_d, h = wall*3, center = true);

        // DC solar jack cutout - opposite short side wall
        translate([0, outer_d/2, floor_t + base_wall_h*0.6])
            rotate([0, 90, 0])
                cylinder(d = dcjack_hole_d, h = wall*3, center = true);

        // zip-tie slots through the floor, two pairs near the ends
        for (yc = [outer_d*0.22, outer_d*0.78])
            translate([outer_w/2, yc, -0.5])
                cube([outer_w*0.5, 6, floor_t + 1], center = true);
    }

    // corner standoffs for M3 heat-set inserts
    for (x = [corner_r + 4, outer_w - corner_r - 4])
        for (y = [corner_r + 4, outer_d - corner_r - 4])
            translate([x, y, floor_t])
                difference() {
                    cylinder(d = insert_boss_d, h = base_wall_h - 2);
                    cylinder(d = insert_pilot_d, h = base_wall_h);
                }

    // board standoffs (row 1, left side of footprint)
    board_x0 = wall + gap; board_y0 = wall + gap;
    for (x = [board_x0 + 3, board_x0 + board_w - 3])
        for (y = [board_y0 + 3, board_y0 + board_d - 3])
            translate([x, y, floor_t])
                cylinder(d = 5, h = board_standoff_h);

    // charger standoffs (row 1, right of board)
    charger_x0 = board_x0 + board_w + gap; charger_y0 = wall + gap;
    for (x = [charger_x0 + 3, charger_x0 + charger_w - 3])
        for (y = [charger_y0 + 3, charger_y0 + charger_d - 3])
            translate([x, y, floor_t])
                cylinder(d = 5, h = charger_standoff_h);

    // battery bay: shallow lip around row 2 so the pack doesn't slide around
    batt_x0 = wall + (interior_w - batt_w)/2;
    batt_y0 = wall + row1_d + gap;
    translate([batt_x0 - 1, batt_y0 - 1, floor_t])
        difference() {
            cube([batt_w + 2, batt_d + 2, 3]);
            translate([1, 1, -0.5])
                cube([batt_w, batt_d, 4]);
        }
}

module lid() {
    difference() {
        rounded_rect(outer_w + 2*lid_wall, outer_d + 2*lid_wall, lid_top_t + skirt_h, corner_r + lid_wall);
        translate([lid_wall - fit_gap/2, lid_wall - fit_gap/2, lid_top_t])
            rounded_rect(outer_w + fit_gap, outer_d + fit_gap, skirt_h + 1, corner_r + fit_gap/2);

        // screw clearance + countersink, aligned to base's corner standoffs
        for (x = [corner_r + 4 + lid_wall, outer_w - corner_r - 4 + lid_wall])
            for (y = [corner_r + 4 + lid_wall, outer_d - corner_r - 4 + lid_wall])
                translate([x, y, -0.5]) {
                    cylinder(d = screw_clear_d, h = lid_top_t + 1);
                    translate([0, 0, lid_top_t - screw_head_depth])
                        cylinder(d1 = screw_clear_d, d2 = screw_head_d, h = screw_head_depth + 0.5);
                }
    }
}

// Laid out side by side, both right-side-up, ready to export/print.
base();
translate([outer_w + 20, 0, 0])
    lid();
