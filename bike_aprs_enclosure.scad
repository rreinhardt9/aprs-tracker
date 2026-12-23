// Bike APRS Tracker Enclosure - parametric OpenSCAD model
// ============================================================
// Houses: LightAPRS 2.0 board, a plain USB-C 1S LiPo charger module
// (TP4056-style - charging only, no solar), a 1S LiPo battery, and a
// standalone push-button battery-level indicator (4 LEDs). SMA antenna
// bulkhead and the charger's USB-C port are cut into the BASE's side
// walls so disconnecting the lid never disturbs wiring. Lid is a cap
// that slides down over the base and is screwed through into 4
// heat-set-insert standoffs; it also carries the indicator's button +
// LED holes, since that's what you'd press/read while riding.
//
// Power design: charge overnight via USB-C (board + charger are both
// off the bike, or at least not ridden, while charging), run all day
// on the LiPo alone. No solar, no simultaneous charge+discharge
// requirement - see PLAN.md for the reasoning that got us here.
//
// LAYOUT (chosen to minimize footprint - see PLAN.md for the
// before/after reasoning):
//   - The LightAPRS board is ROTATED 90 degrees from how it's drawn
//     in its official dimensions image, so its SHORT edge (32.78mm)
//     sets the row depth instead of its long edge (43.6mm).
//   - The charger is NOT given its own floor space. It's stacked on
//     short posts directly above the battery, since the battery
//     (7mm) and charger (9mm) are both much thinner than the height
//     the board+radio module already demands. This removes the
//     charger's 51mm from the width calculation entirely.
//   - The GPS antenna tab (which sticks out past the board's main
//     body - see the board dimension notes below) now points out
//     through the LEFT wall as a smooth rounded (capsule-shaped)
//     protrusion, since rotating the board changed which edge it's
//     on. The charger's USB-C port lives on the BACK wall to make room.
//
// This still isn't a perfectly dense packing - the board (43.6mm
// wide) doesn't fill the full width the battery+posts need (~78mm),
// leaving a roughly 31x33mm empty pocket next to the board. That's
// an accepted, much smaller remainder of the original problem
// (which had ~17mm and ~20mm pockets in two different spots) rather
// than something worth re-deriving via exhaustive bin-packing.
//
// PRINTING ON PLA (no PETG/ASA available):
//   - Use a light color (white/light grey) filament - it reflects
//     more solar heat than dark colors, relevant since this box
//     can sit in the sun on the bike.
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
//   - charger_w/d/h             (whatever USB-C TP4056-style module you buy)
//   - sma_hole_d                (your actual SMA bulkhead connector)
//   - usbc_cutout_w/h           (your charger module's USB-C port position/size)
//   - insert_pilot_d            (your specific brass insert brand)
//   - charger_post_margin's 2mm post inset (only ~1mm clear of the
//     battery bay lip at default values - check in preview, widen
//     charger_post_margin if it looks tight)
//   - indicator_* dims          (generic "1S LiPo battery level indicator"
//     module - no canonical part like the board/charger, dimensions and
//     LED/button spacing vary a lot between listings - these are rough
//     placeholders, not measurements. Pick a real listing first.)
//
// Board body/hole dimensions below ARE measured, from the official
// dimensions drawing: github.com/lightaprs/LightAPRS-2.0/blob/main/
// images/lightaprs-2-0-dimensions.png.
//
// IMPORTANT: this hasn't been rendered/visually verified - no local
// OpenSCAD install in this environment. Preview it (e.g. the online
// playground at ochafik.com/openscad2) before printing.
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

// ---- LightAPRS 2.0 board (ROTATED 90deg from its drawing - see notes above) ----
// Un-rotated body dims, as measured from the dimensions drawing:
board_body_w = 32.78;
board_body_d = 43.60;
// Case-frame dims after rotation (w/d swapped):
board_case_w = board_body_d; // 43.60 - was depth, now the case-frame width
board_case_d = board_body_w; // 32.78 - was width, now the case-frame depth
// GPS antenna tab: sticks out past the shoulder edge, centered on the
// board's (pre-rotation) width. Width is an eyeballed estimate (not
// dimensioned on the source drawing) - verify against the real board.
board_tab_w  = 9;
board_tab_d  = 55.44 - 43.60; // = 11.84mm, shoulder to tip
// Mounting hole insets, measured from nearest body edge (pre-rotation):
board_hole_inset_x     = 1.29; // both sides, explicitly dimensioned
board_hole_inset_y_bot = 2.00; // from the edge opposite the tab, explicitly dimensioned
board_hole_inset_y_top = 2.00; // from the tab-side shoulder edge - ESTIMATE, verify
board_top_clear = 14; // component height clearance (DRA818 module etc.) - still an estimate
board_standoff_h = 4;

// ---- USB-C 1S LiPo charger module (generic TP4056-style, charge-only -
// no solar/LOAD passthrough needed) - stacked above the battery, not
// beside the board. Smaller than the solar-capable module we started
// with, since there's no solar input circuitry to fit. ----
charger_w = 26; charger_d = 17; charger_h = 5;     // VERIFY against whatever module you buy
charger_post_margin = 4; // clearance ring around the battery footprint, both for
                          // the charger's support posts and so posts miss the pouch

// ---- 1S LiPo battery ----
batt_w = 70; batt_d = 34; batt_h = 7;              // PLACEHOLDER - swap in your real LiPo's dims

charger_post_standoff_h = batt_h + 2; // clears the battery + a small air gap for wiring

// ---- GPS tab bump (rounded protrusion) ----
tab_clear  = 1.5; // clearance around the tab inside its rounded pocket
tab_bump_r = board_tab_w/2 + tab_clear; // inner cavity radius

// ---- panel cutouts (VERIFY) ----
sma_hole_d  = 9.5;  // SMA bulkhead panel hole - right wall
usbc_cutout_w = 10; // charger module's USB-C port opening - back wall
usbc_cutout_h = 4;

// ---- battery level indicator (generic push-button + 4 LED module) ----
// Mounted on the LID's underside (hot glue/double-sided tape - no
// printed standoffs modeled, since the exact module footprint isn't
// picked yet), wired in parallel directly across the battery leads.
// No connection to the LightAPRS board at all.
indicator_button_d   = 6;   // button hole diameter
indicator_led_d      = 3;   // each LED hole diameter
indicator_led_count  = 4;
indicator_led_spacing = 6;  // center-to-center between LED holes

// ---- fasteners ----
insert_pilot_d   = 4.0; // M3 heat-set insert pilot hole - VERIFY against your insert brand
insert_boss_d    = 8.0;
screw_clear_d    = 3.4; // M3 clearance
screw_head_d     = 6.0;
screw_head_depth = 1.8;

// ---- derived interior size ----
// Width: the board's rotated width, or the battery + its post-clearance
// ring either side - whichever is larger (battery wins by a good margin).
interior_w = max(board_case_w, batt_w + 2*charger_post_margin);
// Depth: board row + a standard gap + battery's post-clearance ring
// (front AND back of the battery both get charger_post_margin).
interior_d = board_case_d + gap + batt_d + 2*charger_post_margin;

stack_h = max(board_standoff_h + board_top_clear,
              charger_post_standoff_h + charger_h,
              batt_h);
base_wall_h = stack_h + 3; // + wiring clearance

outer_w = interior_w + 2*wall;
outer_d = interior_d + 2*wall;

// ---- component placement (global, so the tab bump can reference it) ----
board_x0 = wall + gap; board_y0 = wall + gap;
batt_x0 = wall + (interior_w - batt_w)/2;
batt_y0 = wall + gap + board_case_d + charger_post_margin;

// Board is oriented so its tab-side shoulder faces the case's LEFT
// (x=0) wall - the tab pokes out through that wall into the bump.
tab_center_y  = board_y0 + board_case_d/2;
tab_attach_x  = board_x0 + 3;                         // embedded a few mm into the interior so the bump blends into the main wall
tab_tip_x     = board_x0 - (board_tab_d + tab_clear); // outward tip, beyond the left wall

// Charger support post positions: a ring charger_post_margin around the
// battery, inset 2mm so posts clear both the battery bay's lip and the
// outer wall. (Flagged above as worth double-checking in preview.)
charger_post_x = [batt_x0 - charger_post_margin + 2, batt_x0 + batt_w + charger_post_margin - 2];
charger_post_y = [batt_y0 - charger_post_margin + 2, batt_y0 + batt_d + charger_post_margin - 2];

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
        translate([tab_attach_x, tab_center_y, 0]) cylinder(r = tab_bump_r + wall, h = floor_t + base_wall_h);
        translate([tab_tip_x, tab_center_y, 0])    cylinder(r = tab_bump_r + wall, h = floor_t + base_wall_h);
    }
}

module tab_bump_inner() {
    hull() {
        translate([tab_attach_x, tab_center_y, floor_t])      cylinder(r = tab_bump_r, h = base_wall_h + 1);
        translate([tab_tip_x + wall, tab_center_y, floor_t]) cylinder(r = tab_bump_r, h = base_wall_h + 1);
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

        // USB-C charger port cutout - back wall (moved here since the
        // tab bump now occupies the left wall). Rectangular, not round -
        // sized/positioned for whatever charger module you buy.
        translate([outer_w/2, outer_d, floor_t + base_wall_h*0.6])
            rotate([90, 0, 0])
                cube([usbc_cutout_w, usbc_cutout_h, wall*3], center = true);

        // zip-tie slots through the floor, two pairs near the ends
        for (yc = [outer_d*0.3, outer_d*0.8])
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
    // locations (rotated into the case frame). The tab-side holes
    // (top_inset) are near board_x0, since the tab faces the left wall;
    // the far holes (bot_inset) are near board_x0 + board_case_w.
    for (x = [board_x0 + board_hole_inset_y_top, board_x0 + board_case_w - board_hole_inset_y_bot])
        for (y = [board_y0 + board_hole_inset_x, board_y0 + board_case_d - board_hole_inset_x])
            translate([x, y, floor_t])
                cylinder(d = 5, h = board_standoff_h);

    // battery bay: shallow lip so the pack doesn't slide around
    translate([batt_x0 - 1, batt_y0 - 1, floor_t])
        difference() {
            cube([batt_w + 2, batt_d + 2, 3]);
            translate([1, 1, -0.5])
                cube([batt_w, batt_d, 4]);
        }

    // charger support posts - tall enough to clear the battery
    // underneath; charger sits on top of these, not on its own floor space.
    for (x = charger_post_x)
        for (y = charger_post_y)
            translate([x, y, floor_t])
                cylinder(d = 5, h = charger_post_standoff_h);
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

        // battery level indicator - button + LED holes, centered on the
        // lid so it's easy to find and press while riding. Module itself
        // mounts to the lid's underside with glue/tape, aligned to these.
        ind_center_x = (outer_w + 2*lid_wall)/2;
        ind_center_y = (outer_d + 2*lid_wall)/2;
        ind_group_w  = indicator_button_d + 6 + (indicator_led_count - 1)*indicator_led_spacing;

        translate([ind_center_x - ind_group_w/2, ind_center_y, -0.5])
            cylinder(d = indicator_button_d, h = lid_top_t + 1);
        for (i = [0 : indicator_led_count - 1])
            translate([ind_center_x - ind_group_w/2 + indicator_button_d + 6 + i*indicator_led_spacing, ind_center_y, -0.5])
                cylinder(d = indicator_led_d, h = lid_top_t + 1);
    }
}

// The tab bump extends into negative X beyond the main case footprint,
// so shift the whole base over to keep every coordinate non-negative
// (purely cosmetic for slicer/viewer convenience - doesn't change fit).
tab_bump_min_x = tab_tip_x - (tab_bump_r + wall);
x_shift = tab_bump_min_x < 0 ? -tab_bump_min_x + 1 : 0;

translate([x_shift, 0, 0])
    base();
translate([x_shift + outer_w + 20, 0, 0])
    lid();
