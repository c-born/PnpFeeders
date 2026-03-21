/*
 * Copyright (C) 2026 DAV
 *
 * BlindsFeeder-Holder.scad
 *
 * Parametric tray/holder for a BlindsFeeder, designed to mount on the
 * PandaPlacer rail via M3 screws through the bottom floor plate.
 *
 * The feeder drops in from the top (+Z) and rests on a ledge running
 * all around the inner rim.
 *
 * Wall cross-section (looking at one side wall, from outside in):
 *
 *   outer face (vertical/straight throughout)
 *   │←lip_wall→│←  ledge  →│
 *   │   1 mm   │            │  ← top lip_h mm  (thin wall, wide opening)
 *   │          ╘════════════╛  ← ledge surface (feeder bottom rim rests here)
 *   │←——  wall_t = 2 mm ——→│  ← body zone     (thick wall, narrow inner)
 *   │                       │
 *   └───────────────────────┘  ← floor
 *
 * The outer face is straight.  The inner face steps OUTWARD (widens) at
 * the ledge height, so the feeder can enter from the top through the wider
 * opening and its bottom rim rests on the upward-facing ledge.
 *
 * For a 100 x 100 mm feeder:
 *   outer ≈ 102 x 102 mm  (feeder + clearance + 2 × lip_wall)
 *   body zone inner ≈ 98 mm  (< feeder → feeder caught on ledge)
 *   top opening     ≈ 100 mm  (≈ feeder → feeder enters freely)
 *   ledge width = wall_t - lip_wall = 1 mm per side
 *
 * ── How to set feeder dimensions ──────────────────────────────────────────────
 *   feeder_length = tape_length + margin_length_begin
 *                  (from BlindsFeeder-3DPrinting.scad)
 *
 *   feeder_width  = render BlindsFeeder-3DPrinting.scad, measure Y bounding-box.
 *                   For the current 8-lane R1206 setup ≈ 90 mm.
 *
 * ── CLI render ────────────────────────────────────────────────────────────────
 *   "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" ^
 *       -o BlindsFeeder-Holder.stl BlindsFeeder-Holder.scad
 *
 * All dimensions in millimeters.
 */

// ── Feeder outer dimensions ────────────────────────────────────────────────────
feeder_length = 120;   // tape_length + margin_length_begin
feeder_width  = 90;    // measure from rendered BlindsFeeder (Y bounding-box)

// ── Holder geometry ────────────────────────────────────────────────────────────
clearance     = 0.2;  // per-side gap between feeder and the top opening
                      // (how freely the feeder drops in)
lip_wall      = 1.0;  // wall thickness in the top zone (thin outer lip)
wall_t        = 2.0;  // wall thickness in the body zone (structural)
                      // ledge width per side = wall_t - lip_wall
lip_h         = 1.0;  // height of the top thin-wall zone (= ledge depth)
floor_t       = 1.5;  // floor plate thickness
holder_height = 10.0; // total Z height

// ── Mounting holes (M3) ───────────────────────────────────────────────────────
// Screw heads sit inside the body zone; threads engage T-nuts in the rail below.
hole_d      = 3.4;   // M3 clearance diameter
hole_grid_x = 25.0;  // grid pitch along feeder length (X)
hole_grid_y = 25.0;  // grid pitch along feeder width  (Y)

countersink       = false; // true = recess for flat/button head screw
countersink_d     = 6.0;
countersink_depth = 1.5;   // requires floor_t >= countersink_depth + 0.8

// ── Cutouts ───────────────────────────────────────────────────────────────────
rib_w    = 6.0;  // solid rib between cutouts (must be > hole_d + 2 mm)
cutout_r = 3.0;  // cutout corner radius

// ─────────────────────────────────────────────────────────────────────────────
e = 0.01;

// ── Derived dimensions ─────────────────────────────────────────────────────────
ledge_step = wall_t - lip_wall;        // ledge width per side (= 1 mm)

// Outer shell — driven by feeder size + clearance + thin lip wall
outer_x = feeder_length + 2 * clearance + 2 * lip_wall;
outer_y = feeder_width  + 2 * clearance + 2 * lip_wall;

// Top zone opening (feeder enters here, fits with clearance on each side)
top_inner_x = feeder_length + 2 * clearance;
top_inner_y = feeder_width  + 2 * clearance;

// Body zone inner (narrower than feeder → feeder rim rests on ledge)
body_inner_x = outer_x - 2 * wall_t;   // = top_inner - 2*ledge_step
body_inner_y = outer_y - 2 * wall_t;

// Floor hole/cutout grid lives in the body zone floor
n_x    = max(1, round(body_inner_x / hole_grid_x));
n_y    = max(1, round(body_inner_y / hole_grid_y));
cell_x = body_inner_x / n_x;
cell_y = body_inner_y / n_y;
cut_w  = cell_x - rib_w;
cut_h  = cell_y - rib_w;

// ── Assertions ────────────────────────────────────────────────────────────────
assert(wall_t > lip_wall,
    "wall_t must be > lip_wall so a ledge is formed");
assert(clearance < ledge_step,
    str("clearance (", clearance, ") must be < ledge_step (", ledge_step,
        ") so the ledge actually catches the feeder"));
assert(rib_w > hole_d + 2,
    str("rib_w (", rib_w, ") must be > hole_d + 2 = ", hole_d + 2));
assert(cut_w > 2 * cutout_r,
    str("Cutout width (", cut_w, " mm) too small — reduce rib_w or increase hole_grid_x"));
assert(cut_h > 2 * cutout_r,
    str("Cutout height (", cut_h, " mm) too small — reduce rib_w or increase hole_grid_y"));
assert(!countersink || floor_t >= countersink_depth + 0.8,
    str("floor_t too thin for countersink depth ", countersink_depth, " mm"));

// ── Console output ────────────────────────────────────────────────────────────
echo(str("=== BlindsFeeder Holder ==="));
echo(str("Outer           : ", outer_x, " x ", outer_y, " x ", holder_height, " mm"));
echo(str("Top opening     : ", top_inner_x, " x ", top_inner_y, " mm  (feeder enters here, clearance ", clearance, "/side)"));
echo(str("Body zone inner : ", body_inner_x, " x ", body_inner_y, " mm  (feeder caught — ledge ", ledge_step, " mm/side)"));
echo(str("Grid            : ", n_x, " x ", n_y, " cells  (", cell_x, " x ", cell_y, " mm each)"));
echo(str("Cutouts         : ", cut_w, " x ", cut_h, " mm  r=", cutout_r));
echo(str("Mounting holes  : ", (n_x-1)*(n_y-1), " positions"));

// ─────────────────────────────────────────────────────────────────────────────

module rrect(w, h, r) {
    r2 = min(r, w/2, h/2);
    offset(r=r2) offset(r=-r2) square([w, h], center=true);
}

module mount_hole(cx, cy) {
    translate([cx, cy, -e]) {
        cylinder(d=hole_d, h=floor_t + 2*e, $fn=24);
        if (countersink)
            translate([0, 0, floor_t - countersink_depth])
                cylinder(d=countersink_d, h=countersink_depth + e, $fn=24);
    }
}

module holder() {
    difference() {
        // ── Outer shell (straight walls, full height) ──────────────────────────
        cube([outer_x, outer_y, holder_height]);

        // ── Body zone cavity (thick 2 mm walls, below ledge) ──────────────────
        translate([wall_t, wall_t, floor_t])
            cube([body_inner_x, body_inner_y, holder_height - floor_t - lip_h]);

        // ── Top zone cavity (thin 1 mm walls, above ledge) ────────────────────
        // Wider than body zone — the step between them IS the ledge.
        translate([lip_wall, lip_wall, holder_height - lip_h])
            cube([top_inner_x, top_inner_y, lip_h + e]);

        // ── Floor cutouts (in body zone floor area) ────────────────────────────
        for (ix = [0 : n_x - 1], iy = [0 : n_y - 1]) {
            cx = wall_t + (ix + 0.5) * cell_x;
            cy = wall_t + (iy + 0.5) * cell_y;
            translate([cx, cy, -e])
                linear_extrude(floor_t + 2*e)
                    rrect(cut_w, cut_h, cutout_r);
        }

        // ── Mounting holes at internal rib crossings ──────────────────────────
        for (ix = [1 : n_x - 1], iy = [1 : n_y - 1]) {
            mount_hole(wall_t + ix * cell_x,
                       wall_t + iy * cell_y);
        }
    }
}

holder();
