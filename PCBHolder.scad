/*
 * PCBHolder.scad
 *
 * Parametric tray holder for bare PCBs on the PandaPlacer rail.
 * PCB top surface height matches BlindsFeeder (10.85 mm) for consistent
 * camera focus across all trays.
 *
 * Supports pcb_count PCBs side-by-side in X, each in its own slot.
 * A central dividing wall provides ledges for adjacent PCBs.
 *
 * Wall cross-section (one side, viewed from outside in):
 *
 *   outer face (straight/vertical throughout)
 *   │←lip_wall→│←  ledge  →│
 *   │   1 mm   │            │  ← top lip_h mm  (thin wall, PCB drops in)
 *   │          ╘════════════╛  ← ledge at ledge_z mm — PCB rests here
 *   │←——  wall_t = 2 mm ————→│  ← body zone (thick wall, narrow inner)
 *   │                         │
 *   └─────────────────────────┘  ← floor (with push-out cutouts)
 *
 * Floor has a cutout grid so PCBs can be gently pushed out from below.
 * Mounting hole pads ensure solid floor material at every screw location
 * regardless of where the cutout grid falls.
 *
 * All dimensions in millimeters.
 *
 * ── CLI render ────────────────────────────────────────────────────────────────
 *   "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" -o PCBHolder.stl PCBHolder.scad
 */

/* [PCB] */
// PCB dimension along the slot direction (X)
pcb_x = 92.7;
// PCB dimension across the slot (Y)
pcb_y = 67.0;
// Number of PCBs side by side in X
pcb_count = 2;
// PCB thickness
pcb_thickness = 1.6;

/* [Height] */
// PCB top surface height above the rail / holder bottom face (mm)
// Must match BlindsFeeder surface height for consistent camera focus.
surface_height = 10.85;
// Total holder Z height. Default = surface_height so lip is flush with PCB top
// (components may extend past the PCB edge, so the wall must not be taller).
holder_height = 10.85;

/* [Walls] */
// Per-side gap between PCB edge and holder wall (mm)
clearance = 0.15;
// Wall thickness in the top lip zone (thin — PCB slides in freely)
lip_wall = 1.0;
// Wall thickness in the body zone; ledge depth = wall_t − lip_wall
wall_t = 2.0;
// Floor plate thickness (mm)
floor_t = 1.5;
// Corner relief radius of the lip opening (mm). A cylinder of this radius is
// drilled at each corner of the lip cavity to the full lip depth, clearing the
// filament bead that collects at inside corners during printing.
// A tangent cut runs from 2 diameters back along each wall to the circle,
// giving a smooth ramp into the relief instead of a sharp 90° transition.
lip_corner_r = .5;

/* [Rail Mounting] */
// Minimum holder X extent (mm). Holder will be padded symmetrically if
// pcb_count × slot_outer_x is less than this. Ensures edges span past
// the T-slot centre gap (rails are 180 mm apart; set to 195 mm).
min_outer_x = 195.0;
// Centre-to-centre X distance between the two mounting rails (mm)
rail_spacing = 180.0;
// Rail mounting hole diameter — M3 clearance
rail_hole_d = 3.1;
// Y positions of rail mounting holes (applied to both rails).
// See echo output for rib Y positions; placing holes on ribs gives best support.
// The pad mechanism ensures solid floor even if holes land on a cutout.
rail_hole_y = [24.0, 45.0];
// Countersink for flush M3 flat-head screws?
countersink = false;
countersink_d = 6.0;
countersink_depth = 1.5;

/* [PCB Mounting Holes] */
// Optional per-PCB through-floor holes [[x, y], ...] relative to PCB lower-left corner.
// The same pattern is applied to every slot.
pcb_hole_d = 3.0;
pcb_holes = []; // e.g. [[3.5, 3.5], [89.2, 3.5], [3.5, 63.5], [89.2, 63.5]]

/* [Floor Cutouts] */
// Target cell pitch for the push-out cutout grid (per slot)
cutout_grid_x = 25.0;
cutout_grid_y = 25.0;
// Rib width between adjacent cutouts. Must be > rail_hole_d + 2 mm.
rib_w = 7.0;
// Cutout corner radius
cutout_r = 3.0;

// ─────────────────────────────────────────────────────────────────────────────
// Derived geometry
// ─────────────────────────────────────────────────────────────────────────────

e = 0.01;
$fn = 24;

ledge_step = wall_t - lip_wall;               // 1.0 mm — depth of ledge
ledge_z    = surface_height - pcb_thickness;  // 9.25 mm — Z of ledge floor
lip_h      = holder_height - ledge_z;         // = pcb_thickness = 1.6 mm when holder_height = surface_height

// Per-slot outer X is set by the thin lip_wall (outer face is vertical throughout).
// The body zone inner is narrower by 2×ledge_step on each side.
slot_outer_x  = pcb_x + 2*clearance + 2*lip_wall;
outer_x       = pcb_count * slot_outer_x;
outer_y       = pcb_y + 2*clearance + 2*lip_wall;

// Symmetric X padding so the holder is at least min_outer_x wide.
x_pad         = max(0, min_outer_x - outer_x) / 2;
eff_outer_x   = outer_x + 2 * x_pad;

// Body zone inner dimensions
body_inner_x  = slot_outer_x - 2*wall_t;   // = pcb_x + 2×clr − 2×ledge_step
body_inner_y  = outer_y      - 2*wall_t;   // = pcb_y + 2×clr − 2×ledge_step

// Floor cutout grid (per slot, within body inner area)
n_cx   = max(1, round(body_inner_x / cutout_grid_x));
n_cy   = max(1, round(body_inner_y / cutout_grid_y));
cell_x = body_inner_x / n_cx;
cell_y = body_inner_y / n_cy;
cut_w  = cell_x - rib_w;
cut_h  = cell_y - rib_w;

// Rail mounting hole X positions (holder centred on rail_spacing)
_rail_dx    = (eff_outer_x - rail_spacing) / 2;
rail_holes_x = [_rail_dx, _rail_dx + rail_spacing];

// Rib crossing positions (for user reference in echo output)
_rib_x_per_slot = [for (ix = [1 : n_cx - 1]) x_pad + wall_t + ix * cell_x];
_rib_y          = [for (iy = [1 : n_cy - 1]) wall_t + iy * cell_y];

// ─────────────────────────────────────────────────────────────────────────────
// Assertions
// ─────────────────────────────────────────────────────────────────────────────

assert(wall_t > lip_wall,
    "wall_t must be greater than lip_wall");
assert(ledge_step > clearance,
    str("ledge_step (", ledge_step, ") must exceed clearance (", clearance, ")"));
assert(ledge_z > floor_t,
    str("ledge_z (", ledge_z, " mm) must be greater than floor_t (", floor_t, " mm)"));
assert(lip_h > 0,
    str("holder_height too low — lip_h (", lip_h, ") must be positive (holder_height must exceed ledge_z = ", ledge_z, " mm)"));
assert(rib_w > rail_hole_d + 2,
    str("rib_w (", rib_w, ") must be > rail_hole_d + 2 = ", rail_hole_d + 2));
assert(cut_w > 2 * cutout_r,
    str("cut_w (", cut_w, " mm) too small — reduce rib_w or cutout_r"));
assert(cut_h > 2 * cutout_r,
    str("cut_h (", cut_h, " mm) too small — reduce rib_w or cutout_r"));
assert(!countersink || floor_t >= countersink_depth + 0.8,
    "floor_t too thin for countersink — increase floor_t");

// ─────────────────────────────────────────────────────────────────────────────
// Echo summary
// ─────────────────────────────────────────────────────────────────────────────

echo("=== PCBHolder ===");
echo(str("Outer          : ", eff_outer_x, " x ", outer_y, " x ", holder_height, " mm",
         (x_pad > 0 ? str("  (padded +", x_pad, " mm/side from ", outer_x, " mm)") : "")));
echo(str("Slots          : ", pcb_count,
         " × (", pcb_x, " × ", pcb_y, " mm PCB, clearance ", clearance, "/side)"));
echo(str("Ledge Z        : ", ledge_z, " mm  →  PCB top = ", ledge_z + pcb_thickness, " mm"));
echo(str("Lip h          : ", lip_h, " mm  (flush with PCB top)"));
echo(str("Cutout grid    : ", n_cx, " × ", n_cy,
         " cells/slot  (", cell_x, " × ", cell_y, " mm each)"));
echo(str("Cutouts        : ", cut_w, " × ", cut_h, " mm  r=", cutout_r));
echo(str("Rib X in slot 0: ", _rib_x_per_slot,
         "  (add ", slot_outer_x, " per additional slot)"));
echo(str("Rib Y          : ", _rib_y));
echo(str("Rail holes X   : ", rail_holes_x));
echo(str("Rail holes Y   : ", rail_hole_y));

// ─────────────────────────────────────────────────────────────────────────────
// Geometry helpers
// ─────────────────────────────────────────────────────────────────────────────

// Mounting hole (with optional countersink)
module _hole(x, y, d) {
    translate([x, y, -e]) {
        cylinder(d=d, h=floor_t + 2*e);
        if (countersink)
            translate([0, 0, floor_t - countersink_depth])
                cylinder(d=countersink_d, h=countersink_depth + 2*e);
    }
}

// Protective pad — keeps floor solid around a hole even if a cutout overlaps.
// Uses difference(cutouts, pads) in the main body so the pad area is exempt
// from cutout removal. Diameter = hole_d + rib_w gives rib_w/2 ring of material.
module _pad(x, y, d) {
    translate([x, y, -e])
        cylinder(d=d + rib_w, h=floor_t + 2*e);
}

// Rounded rectangle (used for floor cutout profiles)
module _rrect(w, h, r) {
    r2 = min(r, w/2, h/2);
    offset(r=r2) offset(r=-r2) square([w, h], center=true);
}

// Tangent-line cuts at the two transition points of a lip corner cylinder.
// (cx, cy) = corner position;  (dx, dy) = ±1 toward cavity in X and Y;  r = radius.
//
// At each transition the cylinder arc meets the flat wall at 90° — the nozzle
// builds a small bead there.  The fix: draw the line from a point 2 diameters
// (4r) along the wall back to its tangent point on the circle, and cut the
// triangular sliver between that line and the existing wall face.
//
// Geometry (external tangent from point P to circle centre O, radius r):
//   P = O + (dx*4r, 0)   distance |OP| = 4r
//   tangent point T:  cosθ = 1/4  →  T = O + r*(1/4, -sqrt(15)/4)   (into wall)
//   wall-face crossing W = O + (dx*r, 0)   (where cylinder meets wall)
//
// The two triangles per corner — one for each wall — are cut to the full lip depth.
module _lip_corner_tangent_cut(cx, cy, dx, dy, r) {
    z0  = holder_height - lip_h;
    s15 = sqrt(15);          // = sqrt((4r)²−r²) / r
    // ── X-parallel wall (material in −dy direction) ──────────────────────────
    //   P=(cx+dx*4r, cy)  T=(cx+dx*r/4, cy−dy*s15*r/4)  W=(cx+dx*r, cy)
    translate([0, 0, z0])
        linear_extrude(lip_h + e)
            polygon([
                [cx + dx*4*r,        cy                  ],   // P – start on wall
                [cx + dx*r/4,        cy - dy*s15*r/4     ],   // T – tangent point
                [cx + dx*r,          cy                  ]    // W – cylinder/wall meet
            ]);
    // ── Y-parallel wall (material in −dx direction) ──────────────────────────
    //   P=(cx, cy+dy*4r)  T=(cx−dx*s15*r/4, cy+dy*r/4)  W=(cx, cy+dy*r)
    translate([0, 0, z0])
        linear_extrude(lip_h + e)
            polygon([
                [cx,                 cy + dy*4*r          ],   // P – start on wall
                [cx - dx*s15*r/4,    cy + dy*r/4          ],   // T – tangent point
                [cx,                 cy + dy*r            ]    // W – cylinder/wall meet
            ]);
}

// ─────────────────────────────────────────────────────────────────────────────
// Main body
// ─────────────────────────────────────────────────────────────────────────────

difference() {

    // ── Outer shell ──────────────────────────────────────────────────────────
    cube([eff_outer_x, outer_y, holder_height]);

    // ── Per-slot cavities ────────────────────────────────────────────────────
    for (i = [0 : pcb_count - 1]) {
        sx = x_pad + i * slot_outer_x;

        // Body zone cavity (below ledge — thick walls, narrow opening)
        translate([sx + wall_t, wall_t, floor_t])
            cube([body_inner_x, body_inner_y,
                  holder_height - floor_t - lip_h + e]);

        // Top zone cavity (above ledge — thin walls, PCB drops in here)
        translate([sx + lip_wall, lip_wall, holder_height - lip_h])
            cube([pcb_x + 2*clearance, pcb_y + 2*clearance, lip_h + e]);

        // Corner relief — cylinder at each lip corner clears filament bead
        // that collects at inside corners during printing.
        for (cx = [sx + lip_wall, sx + lip_wall + pcb_x + 2*clearance],
             cy = [lip_wall,       lip_wall + pcb_y + 2*clearance])
            translate([cx, cy, holder_height - lip_h])
                cylinder(r=lip_corner_r, h=lip_h + e);

        // Tangent-line cuts at the cylinder-to-wall transition, all 4 corners.
        lx = sx + lip_wall;
        ly = lip_wall;
        lw = pcb_x + 2*clearance;
        lh = pcb_y + 2*clearance;
        _lip_corner_tangent_cut(lx,      ly,      +1, +1, lip_corner_r);
        _lip_corner_tangent_cut(lx + lw, ly,      -1, +1, lip_corner_r);
        _lip_corner_tangent_cut(lx,      ly + lh, +1, -1, lip_corner_r);
        _lip_corner_tangent_cut(lx + lw, ly + lh, -1, -1, lip_corner_r);
    }

    // ── Floor cutouts (push-out access), with pads protecting hole sites ─────
    //
    // difference(cutouts, pads) is used as a child of the outer difference.
    // Net effect: A − cavities − (cutouts − pads) − holes
    //           = A − cavities − cutouts + (cutouts ∩ pads) − holes
    // The pads restore floor material where cutouts would otherwise remove it.
    difference() {
        // All floor cutouts
        union() {
            for (i = [0 : pcb_count - 1],
                 ix = [0 : n_cx - 1],
                 iy = [0 : n_cy - 1]) {
                sx = x_pad + i * slot_outer_x;
                cx = sx + wall_t + (ix + 0.5) * cell_x;
                cy =      wall_t + (iy + 0.5) * cell_y;
                translate([cx, cy, -e])
                    linear_extrude(floor_t + 2*e)
                        _rrect(cut_w, cut_h, cutout_r);
            }
        }
        // Pads for all mounting holes
        union() {
            for (rx = rail_holes_x, ry = rail_hole_y)
                _pad(rx, ry, rail_hole_d);
            for (i = [0 : pcb_count - 1], h = pcb_holes)
                _pad(x_pad + i*slot_outer_x + wall_t + clearance + h[0],
                     wall_t + clearance + h[1],
                     pcb_hole_d);
        }
    }

    // ── Mounting holes (drilled through protected floor) ─────────────────────
    // Rail holes (2 rails × len(rail_hole_y) positions each)
    for (rx = rail_holes_x, ry = rail_hole_y)
        _hole(rx, ry, rail_hole_d);

    // PCB mounting holes (same pattern in every slot)
    for (i = [0 : pcb_count - 1], h = pcb_holes)
        _hole(x_pad + i*slot_outer_x + wall_t + clearance + h[0],
              wall_t + clearance + h[1],
              pcb_hole_d);
}
