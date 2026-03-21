/*
 * Copyright (C) 2026 DAV
 *
 * BlindsFeeder-Holder.scad
 *
 * Parametric holder for a BlindsFeeder, mounting to the PandaPlacer rail
 * via M3 screws through the bottom floor plate.
 *
 * Can be used two ways:
 *
 *   1. Stand-alone — render this file directly; set feeder_length and
 *      feeder_width as the top-level variables below.
 *
 *   2. Driven from BlindsFeeder-3DPrinting.scad — set render_holder=true
 *      there; dimensions are computed automatically from the feeder parameters.
 *      In that case this file is loaded with  use <BlindsFeeder-Holder.scad>
 *      and the top-level variables here are ignored.
 *
 * Wall cross-section (one side, viewed from outside in):
 *
 *   outer face (straight/vertical throughout)
 *   │←lip_wall→│←  ledge  →│
 *   │   1 mm   │            │  ← top lip_h mm  (thin wall, wide opening)
 *   │          ╘════════════╛  ← ledge (feeder bottom rim rests here)
 *   │←——  wall_t = 2 mm ——→│  ← body zone (thick wall, narrow inner cavity)
 *   │                       │
 *   └───────────────────────┘  ← floor
 *
 * All dimensions in millimeters.
 *
 * ── CLI render ────────────────────────────────────────────────────────────────
 *   "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" ^
 *       -o BlindsFeeder-Holder.stl BlindsFeeder-Holder.scad
 */

// ── Stand-alone parameters (ignored when called as a module) ──────────────────
// feeder_length = tape_length + margin_length_begin  (from BlindsFeeder-3DPrinting.scad)
// feeder_width  = render BlindsFeeder-3DPrinting.scad and measure Y bounding-box,
//                 or use BlindsFeeder_width(arrayed_tape_lanes) from the library.
feeder_length = 120;
feeder_width  = 90;

// Holder parameters — also available as module arguments (see BlindsFeederHolder below).
holder_clearance  = 0.2;   // per-side gap so feeder drops into the top opening freely
holder_lip_wall   = 1.0;   // wall thickness in the top zone (thin outer lip)
holder_wall_t     = 2.0;   // wall thickness in the body zone; ledge = wall_t - lip_wall
holder_lip_h      = 1.0;   // height of the top thin-wall zone
holder_floor_t    = 1.5;   // floor plate thickness
holder_height     = 10.0;  // total Z height

holder_hole_d     = 3.4;   // M3 clearance diameter
holder_hole_grid_x = 25.0; // mounting hole grid pitch (feeder-length direction)
holder_hole_grid_y = 25.0; // mounting hole grid pitch (feeder-width direction)

holder_countersink       = false;
holder_countersink_d     = 6.0;
holder_countersink_depth = 1.5;

holder_rib_w    = 6.0;     // rib width between floor cutouts (must be > hole_d + 2 mm)
holder_cutout_r = 3.0;     // cutout corner radius

// ─────────────────────────────────────────────────────────────────────────────

module BlindsFeederHolder(
    feeder_length = feeder_length,
    feeder_width  = feeder_width,
    clearance     = holder_clearance,
    lip_wall      = holder_lip_wall,
    wall_t        = holder_wall_t,
    lip_h         = holder_lip_h,
    floor_t       = holder_floor_t,
    height        = holder_height,
    hole_d        = holder_hole_d,
    hole_grid_x   = holder_hole_grid_x,
    hole_grid_y   = holder_hole_grid_y,
    countersink       = holder_countersink,
    countersink_d     = holder_countersink_d,
    countersink_depth = holder_countersink_depth,
    rib_w         = holder_rib_w,
    cutout_r      = holder_cutout_r
) {
    e = 0.01;

    ledge_step   = wall_t - lip_wall;
    outer_x      = feeder_length + 2 * clearance + 2 * lip_wall;
    outer_y      = feeder_width  + 2 * clearance + 2 * lip_wall;
    top_inner_x  = feeder_length + 2 * clearance;
    top_inner_y  = feeder_width  + 2 * clearance;
    body_inner_x = outer_x - 2 * wall_t;
    body_inner_y = outer_y - 2 * wall_t;

    n_x    = max(1, round(body_inner_x / hole_grid_x));
    n_y    = max(1, round(body_inner_y / hole_grid_y));
    cell_x = body_inner_x / n_x;
    cell_y = body_inner_y / n_y;
    cut_w  = cell_x - rib_w;
    cut_h  = cell_y - rib_w;

    assert(wall_t > lip_wall,   "wall_t must be > lip_wall");
    assert(clearance < ledge_step,
        str("clearance (", clearance, ") must be < ledge_step (", ledge_step, ")"));
    assert(rib_w > hole_d + 2,  str("rib_w must be > hole_d + 2 = ", hole_d + 2));
    assert(cut_w > 2 * cutout_r, str("Cutout width ", cut_w, " mm too small"));
    assert(cut_h > 2 * cutout_r, str("Cutout height ", cut_h, " mm too small"));
    assert(!countersink || floor_t >= countersink_depth + 0.8,
        "floor_t too thin for countersink");

    echo(str("=== BlindsFeederHolder ==="));
    echo(str("Outer       : ", outer_x, " x ", outer_y, " x ", height, " mm"));
    echo(str("Top opening : ", top_inner_x, " x ", top_inner_y,
             " mm  (clearance ", clearance, "/side)"));
    echo(str("Body inner  : ", body_inner_x, " x ", body_inner_y,
             " mm  (ledge ", ledge_step, " mm/side)"));
    echo(str("Grid        : ", n_x, " x ", n_y,
             " cells  (", cell_x, " x ", cell_y, " mm each)"));
    echo(str("Cutouts     : ", cut_w, " x ", cut_h, " mm  r=", cutout_r));
    echo(str("Mount holes : ", (n_x-1)*(n_y-1), " positions"));

    module _hole(cx, cy) {
        translate([cx, cy, -e]) {
            cylinder(d=hole_d, h=floor_t + 2*e, $fn=24);
            if (countersink)
                translate([0, 0, floor_t - countersink_depth])
                    cylinder(d=countersink_d, h=countersink_depth + e, $fn=24);
        }
    }

    module _rrect(w, h, r) {
        r2 = min(r, w/2, h/2);
        offset(r=r2) offset(r=-r2) square([w, h], center=true);
    }

    difference() {
        // Outer shell (straight walls throughout)
        cube([outer_x, outer_y, height]);

        // Body zone cavity: thick walls, below the ledge
        translate([wall_t, wall_t, floor_t])
            cube([body_inner_x, body_inner_y, height - floor_t - lip_h]);

        // Top zone cavity: thin walls, above the ledge — wider, feeder enters here
        translate([lip_wall, lip_wall, height - lip_h])
            cube([top_inner_x, top_inner_y, lip_h + e]);

        // Floor cutouts
        for (ix = [0 : n_x - 1], iy = [0 : n_y - 1]) {
            cx = wall_t + (ix + 0.5) * cell_x;
            cy = wall_t + (iy + 0.5) * cell_y;
            translate([cx, cy, -e])
                linear_extrude(floor_t + 2*e)
                    _rrect(cut_w, cut_h, cutout_r);
        }

        // Mounting holes at internal rib crossings
        for (ix = [1 : n_x - 1], iy = [1 : n_y - 1])
            _hole(wall_t + ix * cell_x, wall_t + iy * cell_y);
    }
}

// Stand-alone render
BlindsFeederHolder();
