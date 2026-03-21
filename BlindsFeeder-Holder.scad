/*
 * Copyright (C) 2026 DAV
 *
 * BlindsFeeder-Holder.scad
 *
 * Parametric tray/holder for a BlindsFeeder, designed to mount on the
 * PandaPlacer rail via M3 screws through the bottom floor plate.
 *
 * The feeder drops in from the top (+Z) and rests on a ledge that runs
 * all around the inner rim, 1 mm below the top edge.
 *
 * Wall cross-section (looking inward from one side):
 *
 *   ← lip_width →|← ledge_step →|
 *   ┌─────────────┐               │  ← top of holder
 *   │  outer lip  │  (ledge top)  │  lip_h tall
 *   │  (0.8 mm)   ╘═══════════════╛  ← ledge surface (feeder rim rests here)
 *   │                             │
 *   │       body zone             │  ← feeder body hangs here with clearance
 *   │                             │
 *   └─────────────────────────────┘  ← floor
 *   ←          lip_width          →  (thin outer shell, full height)
 *
 * The outer shell is lip_width (0.8 mm) thick everywhere.
 * At the top lip_h (1 mm), an additional ledge_step protrudes inward,
 * making the total wall 2 mm at the rim.  The feeder's outer edge rests
 * on the resulting horizontal ledge.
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
clearance   = 0.2;   // per-side gap in body zone so feeder drops in freely
lip_width   = 0.8;   // outer shell wall thickness (full height)
wall_t      = 2.0;   // total wall thickness AT THE RIM (lip_width + ledge_step)
lip_h       = 1.0;   // height of the top ledge feature
floor_t     = 1.5;   // floor plate thickness (increase to ~2.5 if countersinking)
holder_height = 10.0; // total Z height

// ── Mounting holes (M3) ───────────────────────────────────────────────────────
hole_d      = 3.4;   // M3 clearance diameter
hole_grid_x = 25.0;  // grid pitch along feeder length (X)
hole_grid_y = 25.0;  // grid pitch along feeder width  (Y)

countersink       = false; // true = cylindrical recess for flat/button head screws
countersink_d     = 6.0;   // screw head diameter
countersink_depth = 1.5;   // recess depth from top of floor

// ── Cutouts ───────────────────────────────────────────────────────────────────
rib_w    = 6.0;   // rib width between cutouts (must be > hole_d + 2 mm)
cutout_r = 3.0;   // cutout corner radius

// ─────────────────────────────────────────────────────────────────────────────
e = 0.01;

// ── Derived ───────────────────────────────────────────────────────────────────
ledge_step = wall_t - lip_width;       // inward protrusion at the rim (= 1.2 mm)

// Body zone: feeder hangs here with a small clearance gap on each side
inner_x = feeder_length + 2 * clearance;
inner_y = feeder_width  + 2 * clearance;

// Outer shell driven by the thin lip (NOT by wall_t)
outer_x = inner_x + 2 * lip_width;
outer_y = inner_y + 2 * lip_width;

// Top opening: narrower by ledge_step on each side — feeder edge rests on this ledge
lip_inner_x = inner_x - 2 * ledge_step;
lip_inner_y = inner_y - 2 * ledge_step;

// Floor hole/cutout grid lives inside the body zone (offset by lip_width)
n_x    = max(1, round(inner_x / hole_grid_x));
n_y    = max(1, round(inner_y / hole_grid_y));
cell_x = inner_x / n_x;
cell_y = inner_y / n_y;
cut_w  = cell_x - rib_w;
cut_h  = cell_y - rib_w;

// ── Assertions ────────────────────────────────────────────────────────────────
assert(wall_t > lip_width,
    "wall_t must be greater than lip_width");
assert(ledge_step > clearance,
    str("ledge_step (", ledge_step, ") must be > clearance (", clearance,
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
echo(str("Body zone inner : ", inner_x, " x ", inner_y, " mm  (clearance ", clearance, " mm/side)"));
echo(str("Ledge step      : ", ledge_step, " mm inward  |  top opening : ", lip_inner_x, " x ", lip_inner_y, " mm"));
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
        // ── Outer shell ───────────────────────────────────────────────────────
        cube([outer_x, outer_y, holder_height]);

        // ── Body zone cavity (below ledge) ────────────────────────────────────
        // Outer wall = lip_width on each side, full height minus lip and floor.
        translate([lip_width, lip_width, floor_t])
            cube([inner_x, inner_y, holder_height - floor_t - lip_h]);

        // ── Lip zone opening (above ledge) ────────────────────────────────────
        // Narrower than the body zone: wall_t on each side = lip_width + ledge_step.
        // The horizontal step between body zone and lip zone IS the ledge.
        translate([wall_t, wall_t, holder_height - lip_h])
            cube([lip_inner_x, lip_inner_y, lip_h + e]);

        // ── Floor cutouts ─────────────────────────────────────────────────────
        for (ix = [0 : n_x - 1], iy = [0 : n_y - 1]) {
            cx = lip_width + (ix + 0.5) * cell_x;
            cy = lip_width + (iy + 0.5) * cell_y;
            translate([cx, cy, -e])
                linear_extrude(floor_t + 2*e)
                    rrect(cut_w, cut_h, cutout_r);
        }

        // ── Mounting holes at internal rib crossings ──────────────────────────
        for (ix = [1 : n_x - 1], iy = [1 : n_y - 1]) {
            mount_hole(lip_width + ix * cell_x,
                       lip_width + iy * cell_y);
        }
    }
}

holder();
