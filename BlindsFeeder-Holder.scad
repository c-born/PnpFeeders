/*
 * Copyright (C) 2026 DAV
 *
 * BlindsFeeder-Holder.scad
 *
 * Parametric tray/holder for a BlindsFeeder, designed to mount on the
 * PandaPlacer rail via M3 screws through the bottom floor plate.
 *
 * The feeder drops in from the top (+Z).
 * Mounting holes are arranged on a uniform grid in the bottom floor —
 * choose any hole(s) to suit the rail T-nut positions.
 * Rectangular cutouts between the grid ribs reduce print material and time.
 * Holes are always in solid rib material; they never land inside a cutout.
 *
 * ── How to set feeder dimensions ──────────────────────────────────────────────
 *   feeder_length = tape_length + margin_length_begin
 *                  (from BlindsFeeder-3DPrinting.scad)
 *
 *   feeder_width  = render BlindsFeeder-3DPrinting.scad in OpenSCAD,
 *                   then read the Y bounding-box extent from the console or
 *                   use Edit > Measure tool.
 *                   For the current 8-lane R1206 setup this is approximately 90 mm.
 *
 * ── CLI render ────────────────────────────────────────────────────────────────
 *   "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" \
 *       -o BlindsFeeder-Holder.stl BlindsFeeder-Holder.scad
 *
 * All dimensions in millimeters.
 */

// ── Feeder dimensions ──────────────────────────────────────────────────────────
feeder_length = 120;   // tape_length + margin_length_begin
feeder_width  = 90;    // measure from rendered BlindsFeeder (Y bounding-box)

// ── Holder geometry ────────────────────────────────────────────────────────────
clearance      = 0.5;  // per-side gap between feeder and holder inner walls
wall_t         = 1.5;  // perimeter wall thickness
                       // (thin — the feeder frame provides its own rigidity)
floor_t        = 1.5;  // floor plate thickness (increase to ~2.5 if countersinking)
holder_height  = 10.0; // total Z height — should be <= BlindsFeeder body height
                       // so the feeder sits proud and is easy to lift out

// ── Mounting holes (M3) ───────────────────────────────────────────────────────
// Holes pass through the floor; screw heads sit in the holder interior,
// threads engage T-nuts in the rail below.
hole_d         = 3.4;  // M3 clearance diameter
hole_grid_x    = 25.0; // hole grid pitch along feeder length (X)
hole_grid_y    = 25.0; // hole grid pitch along feeder width  (Y)

// Optional countersink so screw heads sit flush with the floor surface.
// Requires floor_t >= countersink_depth + 0.8 mm.
countersink        = false;  // set true for countersunk (flat-head) M3 screws
countersink_d      = 6.0;    // M3 flat-head outer diameter
countersink_depth  = 1.5;    // depth of countersink recess from top of floor

// ── Cutouts (lightening holes) ────────────────────────────────────────────────
rib_w    = 6.0;   // rib width between cutouts
                  // Rule: rib_w > hole_d + 2 mm minimum for printable walls
cutout_r = 3.0;   // cutout corner radius

// ─────────────────────────────────────────────────────────────────────────────

e = 0.01;  // epsilon for boolean overlap

// ── Derived dimensions ─────────────────────────────────────────────────────────
inner_x = feeder_length + 2 * clearance;
inner_y = feeder_width  + 2 * clearance;
outer_x = inner_x + 2 * wall_t;
outer_y = inner_y + 2 * wall_t;

// Grid of mounting holes:
//   n_x cells in X, n_y cells in Y.
//   Cell pitch is adjusted so the grid fits the inner floor exactly.
//   Cutouts are centered in each cell.
//   Mounting holes sit at INTERNAL rib crossings (between cells), so they
//   are always in solid material — never overlapping a cutout.
n_x    = max(1, round(inner_x / hole_grid_x));
n_y    = max(1, round(inner_y / hole_grid_y));
cell_x = inner_x / n_x;
cell_y = inner_y / n_y;
cut_w  = cell_x - rib_w;
cut_h  = cell_y - rib_w;

// ── Sanity checks ──────────────────────────────────────────────────────────────
assert(rib_w > hole_d + 2,
    str("rib_w (", rib_w, " mm) must be > hole_d + 2 = ", hole_d + 2, " mm"));
assert(cut_w > 2 * cutout_r,
    str("Cutout width (", cut_w, " mm) too small — reduce rib_w or increase hole_grid_x"));
assert(cut_h > 2 * cutout_r,
    str("Cutout height (", cut_h, " mm) too small — reduce rib_w or increase hole_grid_y"));
assert(!countersink || floor_t >= countersink_depth + 0.8,
    str("floor_t (", floor_t, " mm) too thin for countersink depth ", countersink_depth, " mm"));

// ── Info echoed to console ──────────────────────────────────────────────────────
echo(str("=== BlindsFeeder Holder ==="));
echo(str("Outer footprint : ", outer_x, " x ", outer_y, " x ", holder_height, " mm"));
echo(str("Inner cavity    : ", inner_x, " x ", inner_y, " mm"));
echo(str("Grid            : ", n_x, " cols x ", n_y, " rows  (cell ", cell_x, " x ", cell_y, " mm)"));
echo(str("Cutout size     : ", cut_w, " x ", cut_h, " mm  (r=", cutout_r, ")"));
echo(str("Mounting holes  : ", (n_x-1)*(n_y-1), " positions at internal rib crossings"));

// ─────────────────────────────────────────────────────────────────────────────

// Centered rounded rectangle (2D)
module rrect(w, h, r) {
    r2 = min(r, w/2, h/2);
    offset(r=r2) offset(r=-r2) square([w, h], center=true);
}

// Single mounting hole (with optional countersink from the top face of the floor)
module mount_hole(cx, cy) {
    translate([cx, cy, -e]) {
        // Clearance hole through floor
        cylinder(d=hole_d, h=floor_t + 2*e, $fn=24);
        // Countersink recess (from top of floor, going down)
        if (countersink)
            translate([0, 0, floor_t - countersink_depth])
                cylinder(d=countersink_d, h=countersink_depth + e, $fn=24);
    }
}

module holder() {
    difference() {
        // ── Shell: solid box minus inner cavity ───────────────────────────────
        difference() {
            cube([outer_x, outer_y, holder_height]);
            // Remove inner cavity above floor (open top)
            translate([wall_t, wall_t, floor_t])
                cube([inner_x, inner_y, holder_height]);
        }

        // ── Floor cutouts ─────────────────────────────────────────────────────
        // One cutout centered in each grid cell.
        for (ix = [0 : n_x - 1], iy = [0 : n_y - 1]) {
            cx = wall_t + (ix + 0.5) * cell_x;
            cy = wall_t + (iy + 0.5) * cell_y;
            translate([cx, cy, -e])
                linear_extrude(floor_t + 2*e)
                    rrect(cut_w, cut_h, cutout_r);
        }

        // ── Mounting holes at internal rib crossings ──────────────────────────
        // For an n_x × n_y grid there are (n_x-1)×(n_y-1) internal crossings.
        // Each crossing is at the corner shared by four adjacent cells, well
        // within the rib_w of solid material in every direction.
        for (ix = [1 : n_x - 1], iy = [1 : n_y - 1]) {
            mount_hole(wall_t + ix * cell_x,
                       wall_t + iy * cell_y);
        }
    }
}

holder();
