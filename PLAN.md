# Bicycle APRS Tracker - Build Plan

## Goal
A self-contained APRS tracker mounted on the bike, used for both short commutes
and longer tours. Runs primarily on a LiPo battery; a detachable solar panel
can be plugged in on longer tours to supplement/recharge the battery in the
field.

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

## Power system - LiPo primary, solar supplement

Design: the tracker runs on a 1S LiPo day-to-day. A detachable solar panel
plugs into an external jack only when wanted (long tours); no firmware or
wiring changes needed to switch between the two - plugging in the panel
cable *is* the switch.

- **Charger:** Adafruit "USB / DC / Solar Lithium Ion/Polymer charger - v2"
  (PID 390), $17.50. Has a BATT port (LiPo via JST), a DC/solar input
  (2.1mm barrel jack), and a LOAD output that powers the tracker continuously
  off whichever source is available, charging the battery with any surplus.
- **Battery:** 1S LiPo, ~2000mAh, JST-PH connector. Sits comfortably within
  the board's 2.7-6V input range when wired straight to VBat via the
  charger's LOAD output - no boost converter needed.
- **Solar panel:** small 5-6V panel (~1-2W), lead terminated in a 2.1mm
  barrel plug so it can plug directly into the exterior jack. Not yet
  selected - pick one with a factory-terminated barrel plug, or buy a
  bare-wire panel + a DC plug pigtail.
- **Wiring:** charger board + LiPo live permanently inside the enclosure.
  A panel-mount 2.1mm DC jack is mounted in the enclosure wall, wired to the
  charger's solar/DC input, so the panel plugs in without opening the case.

## Enclosure - 3D printed (library printer, PLA only)

OpenSCAD source: [`bike_aprs_enclosure.scad`](./bike_aprs_enclosure.scad)
(parametric - open in OpenSCAD, adjust constants, export STL).

- **Shape:** two-piece clamshell. Base holds the board, charger, and battery
  on internal standoffs/bays; lid is a cap that slides down over the base
  and screws into 4 heat-set-insert bosses.
- **Cutouts live in the base's side walls** (SMA antenna bulkhead, 2.1mm
  solar jack) - not the lid - so taking the lid off to service the battery
  never disturbs the antenna or solar wiring.
- **Weatherproofing:** no precision gasket channel (unreliable at FDM print
  tolerances) - instead wrap a strip of closed-cell foam weatherstrip tape
  around the base's upper wall before sliding the lid on; the 4 corner
  screws compress it. Good for rain/road spray, not submersion.
- **Mounting to bike:** zip-tie slots molded into the floor, for strapping
  to a rear rack. Antenna cutout faces up (vertical antenna orientation);
  solar jack faces out to a side wall for easy field plug-in.
- **PLA-specific notes:** light/white filament to reduce solar heat gain;
  3+ perimeters and 30-40% infill since PLA is more brittle than PETG; mount
  the box itself somewhere a bit shadier on the bike if possible - only the
  detachable solar panel actually needs direct sun, so the sealed
  electronics box doesn't have to bake all day.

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

## Open items / next decisions

1. **Remaining enclosure placeholders.** `bike_aprs_enclosure.scad`
   flags these inline - update before printing:
   - Battery physical dimensions (depends on the exact LiPo purchased)
   - Adafruit ID 390 charger board's real footprint
   - SMA bulkhead and DC jack panel-hole diameters (depend on exact
     connector parts bought)
   - M3 heat-set insert pilot hole diameter (depends on insert brand)
   - GPS tab width (eyeballed from the dimensions image, not labeled on
     it) and the top mounting holes' exact vertical inset (see above)
2. **Confirm SMA connector situation** on the LightAPRS 2.0 board before
   ordering (pre-populated vs. needs soldering).
3. **Pick the actual solar panel and LiPo battery** (specific products/links
   not yet chosen - just the part types and connector requirements above).
4. **Firmware configuration** (callsign/SSID/beacon settings/digipeater
   path) - explicitly deferred until later in the build.
