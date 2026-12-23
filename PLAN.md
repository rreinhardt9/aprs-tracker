# Bicycle APRS Tracker - Build Plan

## Goal
A self-contained APRS tracker mounted on the bike, used for both short commutes
and longer tours. Runs on a LiPo battery all day (target: 12-14hr riding days),
charged overnight via USB-C from Ross's existing power bank/cables while
resting. A push-button battery-level indicator gives an at-a-glance charge
check without needing to open the case.

## Status
Planning complete for board, power system, and enclosure concept. Not yet
ordered. One enclosure dimension pass still needed once real parts arrive
(see "Open items" below).

## Core hardware

- **Tracker board:** [LightAPRS 2.0](https://qrp-labs.com/lightaprs2.html)
  (APRS-only, no WSPR) - $125, qrp-labs.com. Ships fully assembled
  (SMD pre-soldered). ATmega1284P, Dorji DRA818V radio, u-blox MAX-M8Q GPS
  with onboard patch antenna, BMP180 sensor. Arduino-programmable, firmware
  at github.com/lightaprs.
  - **Confirmed power input spec: 2.7V-6V via USB or VBat pin** (buck-boost
    regulator onboard). This is the 2.0 board's spec - the older 1.0 board
    needed 4.5-10V, don't confuse the two when researching further.
- **Antenna:** 2m band (144-148MHz) antenna with SMA connector - flexible
  "rubber duck" style for durability on a daily-ride bike (vs. a lighter but
  more fragile quarter-wave wire whip). Confirm whether the board's SMA pad
  needs a connector soldered on, or arrives populated, before ordering.

## Power system - LiPo + overnight USB-C charging (solar dropped)

Originally planned as LiPo-primary with a detachable solar panel for long
tours. Reconsidered once the numbers were run: LightAPRS spec figures
(sleep ~5mA, TX bursts ~460mA at low duty cycle) suggest a 2000mAh 1S LiPo
should deliver roughly 20-40hr of runtime even accounting for continuous
GPS draw - not bench-verified, but comfortable margin over the 12-14hr/day
target. That makes in-field solar unnecessary for Ross's actual pattern
(ride all day, rest overnight with power bank access), so the design
dropped solar entirely in favor of a much simpler charge-overnight setup.

- **Board's own USB port doesn't help here:** confirmed via the official
  GitHub docs that the LightAPRS 2.0 has a micro-USB (B type) port with no
  onboard LiPo charge circuit - its USB/VBat input is just a buck-boost
  regulator for powering the board itself, not a battery charger. So a
  separate charger module is still required for overnight charging.
- **Charger:** a plain USB-C 1S LiPo charger module (generic TP4056-style,
  charge-only - no solar/LOAD-passthrough features needed, since charging
  happens while the tracker isn't being ridden). Much smaller than the
  solar-capable module originally planned (~26x17mm vs ~51x23mm). Specific
  product not yet chosen.
- **Battery:** 1S LiPo, ~2000mAh. Sits comfortably within the board's
  2.7-6V VBat input range, wired directly - no boost converter needed.
  **Must be a protected cell** (built-in over-discharge/short-circuit
  protection) since there's no charger-module safety net once charging is
  decoupled from continuous operation the way the solar LOAD-output design
  provided.
- **Battery-level indicator:** a separate, standalone push-button module
  (generic "1S LiPo battery capacity indicator, 4 LED") wired directly in
  parallel across the battery's terminals - no connection to the LightAPRS
  board or firmware. Press the button, it briefly shows charge level on 4
  LEDs, then returns to near-zero idle draw. Mounted on the lid's underside
  (glue/tape) so the button + LEDs are accessible from the top without
  opening the case.
- **Considered and rejected:** exposing a single USB-C port that also taps
  the board's native USB data lines (via a passive USB-C breakout with CC
  resistors) for in-field reprogramming access. More capable, but adds a
  splice into the board's USB pads - went with the simpler charge-only port
  instead. Worth revisiting later if field firmware access becomes useful.

## Enclosure - 3D printed (library printer, PLA only)

OpenSCAD source: [`bike_aprs_enclosure.scad`](./bike_aprs_enclosure.scad)
(parametric - open in OpenSCAD, adjust constants, export STL).

- **Shape:** two-piece clamshell. Base holds the board, battery, and the
  charger (stacked on posts above the battery) on internal standoffs/bays;
  lid is a cap that slides down over the base and screws into 4
  heat-set-insert bosses. The lid also carries the battery-level
  indicator's button + LED holes.
- **Cutouts live in the base's side walls** (SMA antenna bulkhead, the
  charger's USB-C port) - not the lid - so taking the lid off to service
  the battery never disturbs the antenna or charging wiring.
- **Weatherproofing:** no precision gasket channel (unreliable at FDM print
  tolerances) - instead wrap a strip of closed-cell foam weatherstrip tape
  around the base's upper wall before sliding the lid on; the 4 corner
  screws compress it. Good for rain/road spray, not submersion.
- **Mounting to bike:** zip-tie slots molded into the floor, for strapping
  to a rear rack. Antenna cutout faces up (vertical antenna orientation).
- **PLA-specific notes:** light/white filament to reduce heat buildup in the
  sun; 3+ perimeters and 30-40% infill since PLA is more brittle than PETG.

## Licensing / operation

Ross holds an amateur radio license, so transmitting on 144.390MHz (US APRS)
under his callsign is covered. Firmware config (callsign, SSID, comment,
digipeater path, beacon interval) still needs to be set - deferred until
we're ready to flash the board.

## Board mechanical details (confirmed)

The board is not a plain rectangle: per the official dimensions drawing
([lightaprs-2-0-dimensions.png](https://github.com/lightaprs/LightAPRS-2.0/blob/main/images/lightaprs-2-0-dimensions.png)),
the main body is 32.78 x 43.6mm, with a narrow tab (holding the GPS patch
antenna) sticking out 11.84mm past the body's top edge, beyond where the
top two mounting holes sit. All 4 mounting holes are measured: 1.29mm
inset from the side edges, 2.0mm inset from the bottom edge (both
explicitly dimensioned on the drawing); the top holes' 2.0mm inset from
the shoulder mirrors the bottom but isn't explicitly labeled, so treat it
as a good estimate, not a measurement.

`bike_aprs_enclosure.scad` now places the 4 board standoffs at these real
hole positions (not generic corner insets). The main case is sized
tightly to the board's body (not the tab) + charger + battery; the GPS
tab gets its own small rounded, capsule-shaped protrusion grafted onto
the front wall (a hull of two cylinders, smoothed into the main wall -
not a boxy appendage), so it isn't crushed and keeps sky view through
the PLA.

Not yet rendered/visually verified - no local OpenSCAD install in this
environment. Check it in the [online playground](https://ochafik.com/openscad2)
before printing.

## Footprint tightened (board rotated, charger stacked)

The first pass at this layout (board + charger side by side, battery in
its own row below) left real dead space: the charger (23mm deep) didn't
fill the 43.6mm-deep row the taller board forced it into, and the
battery (70mm wide) didn't fill the row's full width. Interior came out
to roughly 87 x 81mm.

Two changes shrank that significantly:
- **The board is rotated 90 degrees** from how it's drawn in the official
  dimensions image, so its short edge (32.78mm) sets the row depth
  instead of its long edge (43.6mm). This also flipped which wall the
  GPS tab bump and DC solar jack are on - see comments in the `.scad`
  file.
- **The charger is stacked on short posts directly above the battery**
  instead of getting its own floor space next to the board. Both the
  battery (7mm) and charger (9mm) are much thinner than the height the
  board + radio module already demands, so this was free vertical
  headroom.

New interior is roughly 78 x 78mm - about 13% less area, and a much
more square, practical shape than before. There's still a small (~31 x
33mm) empty pocket next to the board, since the battery+post-clearance
footprint is wider than the rotated board - an accepted minor remainder
rather than something worth exhaustively re-deriving.

(Note: dropping solar afterward didn't change this math - the charger
got smaller, not removed, since it's still stacked above the battery.)

## Open items / next decisions

1. **Remaining enclosure placeholders.** `bike_aprs_enclosure.scad`
   flags these inline - update before printing:
   - Battery physical dimensions (depends on the exact LiPo purchased)
   - USB-C charger module's real footprint and USB-C port position
   - SMA bulkhead panel-hole diameter (depends on the connector bought)
   - M3 heat-set insert pilot hole diameter (depends on insert brand)
   - GPS tab width (eyeballed from the dimensions image, not labeled on
     it) and the top mounting holes' exact vertical inset (see above)
   - Battery-level indicator module's dimensions/LED-button spacing (no
     canonical part picked yet - generic category, varies by listing)
2. **Confirm SMA connector situation** on the LightAPRS 2.0 board before
   ordering (pre-populated vs. needs soldering).
3. **Pick the actual parts** - USB-C charger module, LiPo battery
   (**must be a protected cell**), and battery-level indicator module
   (specific products/links not yet chosen).
4. **Firmware configuration** (callsign/SSID/beacon settings/digipeater
   path) - explicitly deferred until later in the build.
