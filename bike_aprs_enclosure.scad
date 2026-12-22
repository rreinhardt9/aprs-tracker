// Bike APRS Tracker Enclosure - parametric OpenSCAD model
// ============================================================
// Houses: LightAPRS 2.0 board, Adafruit USB/DC/Solar LiPo
// charger (ID 390), and a 1S LiPo battery. SMA antenna bulkhead
// and 2.1mm DC solar jack are cut into the BASE's side walls so
// disconnecting the lid never disturbs wiring. Lid is a cap that
// slides down over the base and is screwed through into 4
// heat-set-insert standoffs.
//
// MAIN BOX FITS THE BOARD'S BODY ONLY. The LightAPRS 2.0 isn't a
// plain rectangle - a narrow tab (holding the GPS patch antenna)
// sticks out past the main body's mounting holes. Rather than
// sizing the whole case to swallow that tab, the case is sized
// tightly to the body + charger + battery, and the tab gets its
// own small rounded (capsule-shaped) protrusion grafted onto the
// front wall - smoothed into the main wall via a hull(), not a
// boxy appendage. See tab_bump_outer()/tab_bump_inner() below.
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
//   - board_tab_w               (GPS antenna tab width - eyeballed from
//                                 the dimensions image, not labeled on it)
//   - board_hole_inset_y_top    (top mounting holes aren't explicitly
//                                 dimensioned on the source image - this
//                                 mirrors the bottom holes' 2.0mm inset
//                                 as a reasonable guess, not a measurement)
//   - charger_w/d/h             (Adafruit ID 390 actual footprint)
//   - sma_hole_d / dcjack_hole_d (your actual connector parts)
//   - insert_pilot_d             (your specific brass insert brand)
//
// Board body/hole dimensions below ARE measured, from the official
// dimensions drawing: github.com/lightaprs/LightAPRS-2.0/blob/main/
// images/lightaprs-2-0-dimensions.png.
//
// IMPORTANT: preview this in OpenSCAD before printing (e.g. the
// online playground at ochafik.com/openscad2) - the zip-tie slot
// nearest the tab bump may need nudging if it visibly overlaps the
// bump's rounded base once rendered; flagged inline below too.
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
// LightAPRS 2.0 main body - GPS tab excluded, handled separately below.
board_body_w = 32.78;
board_body_d = 43.60;
// GPS antenna tab: sticks out past the body's edge where the top two
// mounting holes are, centered on the body's width. Width is an
// eyeballed estimate (not dimensioned on the source drawing) - verify
// against the board itself.
board_tab_w  = 9;
board_tab_d  = 55.44 - 43.60; // = 11.84mm, shoulder to tip
// Mounting hole insets, measured from nearest body edge:
board_hole_inset_x     = 1.29; // both sides, explicitly dimensioned
board_hole_inset_y_bot = 2.00; // from the edge opposite the tab, explicitly dimensioned
board_hole_inset_y_top = 2.00; // from the tab-side shoulder edge - ESTIMATE, verify
board_top_clear = 14; // component height clearance (DRA818 module etc.) - still an estimate
board_standoff_h = 4;

charger_w = 51; charger_d = 23; charger_h = 9;     // Adafruit ID 390 - VERIFY
charger_standoff_h = 2;

batt_w = 70; batt_d = 34; batt_h = 7;              // PLACEHOLDER - swap in your real LiPo's dims

// ---- GPS tab bump (rounded protrusion) ----
tab_clear    = 1.5; // clearance around the tab inside its rounded pocket
tab_bump_r   = board_tab_w/2 + tab_clear; // inner cavity radius

// ---- panel cutouts (VERIFY) ----
sma_hole_d    = 9.5; // SMA bulkhead panel hole
dcjack_hole_d = 8.0; // 2.1mm DC barrel jack panel hole

// ---- fasteners ----
insert_pilot_d   = 4.0; // M3 heat-set insert pilot hole - VERIFY against your insert brand
insert_boss_d    = 8.0;
screw_clear_d    = 3.4; // M3 clearance
screw_head_d     = 6.0;
screw_head_depth = 1.8;

// ---- derived interior size (board BODY only - tab lives in the bump) ----
row1_w = board_body_w + gap + charger_w;
row1_d = max(board_body_d, charger_d);
interior_w = max(row1_w, batt_w);
interior_d = row1_d + gap + batt_d;

stack_h = max(board_standoff_h + board_top_clear,
              charger_standoff_h + charger_h,
              batt_h);
base_wall_h = stack_h + 3; // + wiring clearance

outer_w = interior_w + 2*wall;
outer_d = interior_d + 2*wall;

// ---- component placement (global, so the tab bump can reference it) ----
board_x0 = wall + gap; board_y0 = wall + gap;
charger_x0 = board_x0 + board_body_w + gap; charger_y0 = wall + gap;
batt_x0 = wall + (interior_w - batt_w)/2;
batt_y0 = wall + row1_d + gap;

// Board is oriented so its tab-side shoulder faces the case's near
// (y=0) wall - the tab pokes out through that wall into the bump below.
tab_center_x  = board_x0 + board_body_w/2;
tab_attach_y  = board_y0 + 3;                         // embedded a few mm into the interior so the bump blends into the main wall
tab_tip_y     = board_y0 - (board_tab_d + tab_clear); // outward tip, beyond the front wall

module rounded_rect(w, d, h, r) {
    hull() {
        for (x = [r, w - r])
            for (y = [r, d - r])
                translate([x, y, 0])
                    cylinder(r = r, h = h);
    }
}

// Smooth capsule-shaped protrusion for the GPS tab - a hull of two
// cylinders, not a boxy rectangular appendage. Outer adds the wall
// shell; inner is the hollow the tab actually sits in, inset by
// `wall` from the true tip so a rounded cap of plastic closes it off.
module tab_bump_outer() {
    hull() {
        translate([tab_center_x, tab_attach_y, 0]) cylinder(r = tab_bump_r + wall, h = floor_t + base_wall_h);
        translate([tab_center_x, tab_tip_y, 0])    cylinder(r = tab_bump_r + wall, h = floor_t + base_wall_h);
    }
}

module tab_bump_inner() {
    hull() {
        translate([tab_center_x, tab_attach_y, floor_t])        cylinder(r = tab_bump_r, h = base_wall_h + 1);
        translate([tab_center_x, tab_tip_y + wall, floor_t])    cylinder(r = tab_bump_r, h = base_wall_h + 1);
    }
}

module base() {
    difference() {
        union() {
            rounded_rect(outer_w, outer_d, floor_t + base_wall_h, corner_r);
            tab_bump_outer();
        }
        union() {
            translate([wall, wall, floor_t])
                rounded_rect(outer_w - 2*wall, outer_d - 2*wall, base_wall_h + 1, max(corner_r - wall, 0.1));
            tab_bump_inner();
        }

        // SMA bulkhead cutout - right side wall, centered, near top
        translate([outer_w, outer_d/2, floor_t + base_wall_h*0.6])
            rotate([0, 90, 0])
                cylinder(d = sma_hole_d, h = wall*3, center = true);

        // DC solar jack cutout - left side wall
        translate([0, outer_d/2, floor_t + base_wall_h*0.6])
            rotate([0, 90, 0])
                cylinder(d = dcjack_hole_d, h = wall*3, center = true);

        // zip-tie slots through the floor, two pairs near the ends.
        // NOTE: check in preview that the first slot doesn't clip the
        // tab bump's rounded base - nudge the 0.35 fraction if it does.
        for (yc = [outer_d*0.35, outer_d*0.85])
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

    // board standoffs - positioned at the board's actual mounting hole
    // locations. Tab-side (top_inset) holes are near board_y0, since
    // the tab faces the front wall; the far holes (bot_inset) are near
    // board_y0 + board_body_d.
    for (x = [board_x0 + board_hole_inset_x, board_x0 + board_body_w - board_hole_inset_x])
        for (y = [board_y0 + board_hole_inset_y_top, board_y0 + board_body_d - board_hole_inset_y_bot])
            translate([x, y, floor_t])
                cylinder(d = 5, h = board_standoff_h);

    // charger standoffs (row 1, right of board)
    for (x = [charger_x0 + 3, charger_x0 + charger_w - 3])
        for (y = [charger_y0 + 3, charger_y0 + charger_d - 3])
            translate([x, y, floor_t])
                cylinder(d = 5, h = charger_standoff_h);

    // battery bay: shallow lip around row 2 so the pack doesn't slide around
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

// The tab bump extends into negative Y beyond the main case footprint,
// so shift the whole base over to keep every coordinate non-negative
// (purely cosmetic for slicer/viewer convenience - doesn't change fit).
tab_bump_min_y = (tab_tip_y - (tab_bump_r + wall));
y_shift = tab_bump_min_y < 0 ? -tab_bump_min_y + 1 : 0;

translate([0, y_shift, 0])
    base();
translate([outer_w + 20, y_shift, 0])
    lid();
