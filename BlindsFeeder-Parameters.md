# BlindsFeeder Parameter Reference

All dimensions in **millimeters** unless noted. Parameters are split across three levels:
`TapeDefinition` → `LaneDefinition` → `BlindsFeeder` (module).

---

## Concepts and Geometry

### Tape cross-section (end view, Y-Z plane)

The tape lies in the channel with its embossed pocket hanging **downward** into a cavity in the feeder floor. `tape_thickness` is measured at the sprocket-hole area (the flat part of the tape, *not* counting the pocket).

```
Z ▲
  │                                   sprocket hole
  │  ┌──────────────────────────────────────●───┐  ← top of tape
  │  │          flat tape body              │   │  } tape_thickness
  │  │    ┌─────────────────────┐           │   │  ← underside of flat tape
  │  │    │   embossed pocket   │    (air)  │   │  } pocket_portrusion
  │  │    │   (part sits here)  │           │   │
  │  └────┴─────────────────────┴───────────┴───┘  ← feeder floor (floor_thickness)
  │
  │  ←──────────────── tape_width ────────────────►
  └────────────────────────────────────────────────── Y
       ←sprocket_dist→
       (from edge to sprocket centre = 1.75 mm)
```

**Total tape height** = `tape_thickness + pocket_portrusion`
→ so `pocket_portrusion = total_tape_height − tape_thickness`

The top surface of the tape relative to the feeder base = `floor_thickness + pocket_portrusion + tape_thickness`.

> **Spelling note:** The parameter is named `pocket_portrusion` in the library source (typo for *protrusion*). This document uses the same spelling to match the code.

- **Embossed tape**: pocket bulges *down* from the tape underside → `pocket_portrusion > 0`.
- **Flat tape** (e.g. 0402, 0603): pocket does not protrude → `pocket_portrusion = 0`.
- **No tape / pocket feeder**: no physical tape; the feeder tray *is* the pocket → `tape_thickness` very thin (e.g. 0.2 mm), `pocket_portrusion` set to the part height, `pocket_length` set to part length, `sprocket_thorns=0`.

### Feeder wall cross-section (Y-Z plane, one side)

```
Z ▲
  │         wall top
  │      ─────┬─────────────────────── wall_height
  │           │←cover_slot→│
  │           │            └─── V-slot that grips the cover
  │      ─────┤  ← knee (overhang clamps tape down)
  │           │← overhang →│  tape surface + cover_vertical_play
  │      ─────┤            tape surface  (tape_surface_height_net)
  │     ╔═════╗  } pocket_portrusion (cavity for embossed pocket)
  │═════╩═════╩═══════════  floor_thickness
  └─────────────────────────────────────────────────────── Y
           │◄────── tape_eff/2 = (tape_width+tape_play)/2 ──►│
```

- The wall has an **inward overhang** at the tape surface to clamp the tape sideways and push it down.
- Above that, a **V-slot** grips the edges of the sliding cover.

### Cover and blinds

The cover is a flat strip that slides over the top of the tray.

```
 Cover closed:          Cover open (shifted by one pocket_pitch):
 ┌──────────────┐       ┌──────────────┐
 │  ████  ████  │       │  ████  ████  │
 │  ████  ████  │  ──►  │        ████  │
 │  ████  ████  │       │  open! ████  │
 └──────────────┘       └──────────────┘
   blinds cover over      pocket exposed
   each pocket
```

- `blinds=true` (default): cover has openings ("blinds") exactly over alternate pockets, offset by half pitch. Shift cover one pitch to expose the pick pocket, shift back to cover it.
- `blinds=false`: cover has no openings. Used for large trays or parts that need a fully open top.

---

## `TapeDefinition` Parameters

Describes one tape format. All tolerances are **per-side**.

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tape_width` | `8` | Nominal tape width. EIA-481-C standard: 8, 12, 16, 24, 32, 44, 56 mm. Must be a multiple of 4 mm. |
| `tape_thickness` | `0.5` | Thickness at the sprocket hole area (not counting pocket protrusion). Paper tapes ≈0.5 mm, embossed plastic ≈0.3 mm. |
| `pocket_portrusion` | `0` | How far the embossed pocket bulges **upward** from the underside of the tape. Set `0` for non-embossed (flat) tapes. |
| `pocket_pitch` | `2` | Pocket-to-pocket distance along the tape. EIA-481-C standard: 2 mm (0402 and smaller), 4 mm (0603–1206), 8 mm, 12 mm, 16 mm, etc. |
| `pocket_width` | `2.25` | Width of the pocket across the tape (X direction in EIA). Should be slightly larger than the part. |
| `pocket_length` | `0` | Length of the pocket along the tape (Y direction in EIA). **Set non-zero only for pocket feeders** (no physical tape). The feeder tray will have printed compartment walls at this pitch. For real tapes set to `0`. |
| `tape_play` | `0.0` | Per-side horizontal fit tolerance for the tape channel. Negative = tighter, positive = looser. Use `−0.03` for a snug fit, `+0.1` for a loose fit. |
| `cover_play` | `0.1` | Per-side horizontal fit tolerance for the cover. |
| `blinds` | `true` | Whether the cover uses the blinds pattern (openings over alternate pockets). Set `false` for open-top tray style. |
| `sprocket_thorns` | `1` | Every Nth sprocket hole gets a thorn protrusion that engages the tape sprocket holes to prevent the tape creeping. `0` = no thorns (required when there is no tape). `1` = every hole, `2` = every other hole. |
| `nozzle_diameter` | `1` | Nozzle diameter hint (used only for the experimental drag handle, not normally needed). |

### Quick-reference tape types

| Component | tape_width | tape_thickness | pocket_portrusion | pocket_pitch | pocket_width | Notes |
|-----------|-----------|---------------|------------------|-------------|-------------|-------|
| 0402 | 8 | 0.5 | 0 | 2 | 2.25 | Small pitch, all sprocket holes align |
| 0603 | 8 | 1.1 | 0 | 4 | 2.5 | |
| 1206 (tape) | 8 | 0.8 | 0 | 4 | 3.5 | |
| 1206 (pocket, no tape) | 8 | 0.2 | 0.8 | 4 | 3.5 | `pocket_length=2.1`, `sprocket_thorns=0` |
| SOT-23 | 8 | 0.4 | 1.6 | 4 | 3.1 | `blinds=false` |
| 12 mm general | 12 | 0.4 | 1.2 | 8 | 5 | `sprocket_thorns=2` |
| Crystal (12 mm) | 12 | 0.3 | 0.9 | 4 | 5 | `sprocket_thorns=2` |
| QLFP64 tray | 16 | 1.6 | 0 | 16 | 12.1 | `pocket_length=12.1`, `blinds=false`, `sprocket_thorns=0` |

---

## `LaneDefinition` Parameters

Bundles a `TapeDefinition` with count and labels for one entry in `arrayed_tape_lanes`.

| Parameter | Description |
|-----------|-------------|
| `number` | How many identical side-by-side lanes to create for this tape type. Saves repeating a `TapeDefinition` for multiple reels. |
| `tape_definition` | A `TapeDefinition(...)` value. |
| `part_label` | Array of strings for OCR label lines, e.g. `["R1206", "10K"]`. Used for OpenPNP vision OCR identification. |

### Example

```openscad
LaneDefinition(2, tape0603, ["C0603", "10uF"])
// Creates two adjacent 0603 lanes, each labelled "C0603 / 10uF"
```

---

## `BlindsFeeder` Module Parameters

The top-level call that generates all geometry. Only the parameters most likely to need changing are described here; the rest have sensible defaults.

### Lane / tape layout

| Parameter | Default | Description |
|-----------|---------|-------------|
| `arrayed_tape_lanes` | `[]` | Array of `LaneDefinition(...)` calls. Lanes are arranged in order along the Y axis. |
| `tape_length` | `44` | Length of the usable tape section in mm. Use multiples of 4 mm; OpenPNP counts pockets from this. Does not include margins. |
| `margin_length_begin` | `0` | Extra length added **before** the tape (at the pick end). Used for the OCR label zone. Typically 20 mm. |
| `margin_length_end` | `0` | Extra length added **after** the tape (at the feed end). |
| `margin_width` | `5` | Side margins added on each outer edge of the lane array. Contains fiducials. Keep at 5 mm for OpenPNP compatibility. |

### Geometry

| Parameter | Default | Description |
|-----------|---------|-------------|
| `wall_width` | `1` | Thickness of the walls separating lanes and at the outer edges. Keep at 1 mm for OpenPNP auto-setup support. |
| `floor_thickness` | `0.4` (2 layers) | Feeder tray floor thickness. Thin by design — the feeder is glued/taped to a solid surface (the PandaPlacer rail). |
| `tape_orientation` | `-1` | `−1` (default): sprocket holes at the top edge, tape feeds in the −X direction. `+1`: sprocket holes at the bottom. Changing this affects "Rotation in Tape" in OpenPNP — leave at `−1` unless you have a specific reason. |
| `tape_align` | `0.5` | Aligns the pocket grid when `tape_length` is not a multiple of 4 mm. `0`=left, `0.5`=centre, `1`=right. Non-centre values require manually adjusting the edge distance in OpenPNP. |
| `underhang` | `0.05` | Inward taper of the lower wall face — makes walls narrowest at the top, clamping the tape and driving it down. |
| `overhang` | `0.15` | How far the wall lip protrudes over the tape surface to hold the tape down. |

### Cover

| Parameter | Default | Description |
|-----------|---------|-------------|
| `cover_play` | set per tape | Per-side horizontal gap between cover and slot wall. Set in `TapeDefinition`. |
| `cover_vertical_play` | `0.46` | Vertical gap above the tape surface the cover rides over. The library default was 0.08; this copy uses 0.46 to clear printed pockets. |
| `cover_slot` | `0.5` | Depth of the V-slot the cover edge rides in. |
| `blinds_opening_ratio` | `1.05` | Width of the blinds openings relative to half the pocket pitch. >1.0 makes the opening slightly wider than the pocket. |
| `blinds_closed_when_flush` | `false` | If `true`, the blinds close when the cover is flush with the tape-begin edge. Default `false` = blinds close when flush with the tape-end edge. |

### What to render (booleans)

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tray` | `true` | Render the feeder tray body. |
| `cover` | `true` | Render the sliding cover(s). |
| `label` | `true` | Render the OCR label plate. |
| `margin` | `true` | Render the margin zones (fiducials). Set `false` only for debugging. |
| `debug` | `false` | In OpenSCAD preview (`F5`), shows the cover in the open position so you can see inside. Has no effect on `F6` full render / STL export. |

### Cover print layout

| Parameter | Default | Description |
|-----------|---------|-------------|
| `covers_to_the_right` | `false` | When `true`, covers are placed to the right of the tray on the bed. Use `false` (covers below tray) for wide feeders; `true` for very long feeders where the cover would fall off the right edge. |
| `gap` | `2` | Gap between tray and covers as printed on the bed. |

### Sprockets

| Parameter | Default | Description |
|-----------|---------|-------------|
| `sprocket_pitch` | `4` | Sprocket hole pitch. 4 mm per EIA-481-C — do not change. |
| `sprocket_dist` | `1.75` | Distance from tape edge to sprocket hole centre. 1.75 mm per EIA-481-C — do not change. |
| `sprocket_diameter0` | `1.8` | Printed thorn diameter at base. Slightly oversized vs. the EIA nominal 1.5 mm to compensate for filament shrinkage. |
| `sprocket_diameter1` | `1.6` | Printed thorn diameter at tip. |
| `sprocket_max_height` | `1` | Maximum thorn height. Reduce for very thick paper tapes. |

### OCR label

| Parameter | Default | Description |
|-----------|---------|-------------|
| `ocr_font` | `"Liberation Mono"` | Font for OCR labels. Liberation Mono is the font expected by OpenPNP's OCR pipeline. |
| `ocr_font_size` | `6` | Font size in points. |

---

## `BlindsFeederHolder` Parameters

The holder is a rectangular tray that the feeder drops into from the top.
See `BlindsFeeder-Holder.scad` for stand-alone use; when called from `BlindsFeeder-3DPrinting.scad` with `render_holder=true` the dimensions are computed automatically.

### Holder wall cross-section (one side, viewed from outside)

```
 outer face (vertical throughout)
 │← lip_wall →│←    ledge    →│
 │    1 mm    │                │  ← top lip_h mm zone (thin wall, wide opening)
 │            ╘════════════════╛  ← upward-facing ledge; feeder bottom rim rests here
 │←────── wall_t = 2 mm ──────→│  ← body zone (thick wall, narrow cavity)
 │                              │
 └──────────────────────────────┘  ← floor (floor_t thick)
```

The feeder's outer rim is slightly smaller than the top opening (`top_inner = feeder_width + 2×clearance`) and is caught by the ledge (`ledge = wall_t − lip_wall = 1 mm`).

### Dimension parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `feeder_length` | `120` | Length of the feeder (X). When called from the 3DPrinting file: `BlindsFeeder_length(tape_length, margin_length_begin)`. |
| `feeder_width` | `90` | Width of the feeder (Y). When called from the 3DPrinting file: `BlindsFeeder_width(arrayed_tape_lanes)`. |
| `clearance` | `0.2` | Per-side gap so the feeder drops into the top opening freely. |
| `lip_wall` | `1.0` | Wall thickness at the top (thin outer lip). |
| `wall_t` | `2.0` | Wall thickness in the body zone. Must be > `lip_wall`. The ledge depth = `wall_t − lip_wall` = 1 mm. |
| `lip_h` | `1.0` | Height of the thin-wall top zone (lip). |
| `floor_t` | `1.5` | Floor plate thickness. |
| `height` | `10.0` | Total holder height. |

### Mounting holes

Holes are placed at the crossings of internal ribs between floor cutouts — they are guaranteed never to overlap a cutout.

```
 Floor plan (example 2×3 grid):

 ┌──────────────────────────────────┐
 │  wall_t                          │
 │  ┌────────┬───┬────────┐         │
 │  │ cutout │rib│ cutout │         │
 │  ├────────┼─●─┼────────┤  ← rib crossing = mounting hole
 │  │ cutout │rib│ cutout │
 │  ├────────┼─●─┼────────┤
 │  │ cutout │rib│ cutout │
 │  └────────┴───┴────────┘
 │                                  │
 └──────────────────────────────────┘
```

| Parameter | Default | Description |
|-----------|---------|-------------|
| `hole_d` | `3.4` | M3 clearance hole diameter (3.4 mm for M3 bolt). |
| `hole_grid_x` | `25.0` | Target hole grid pitch along feeder length. The code rounds to the nearest whole number of cells that fit. |
| `hole_grid_y` | `25.0` | Target hole grid pitch across feeder width. |
| `countersink` | `false` | Add a countersink (flat-head bolt). |
| `countersink_d` | `6.0` | Countersink diameter. |
| `countersink_depth` | `1.5` | Countersink depth. Requires `floor_t ≥ countersink_depth + 0.8`. |
| `rib_w` | `6.0` | Width of the solid rib between cutouts. Must be > `hole_d + 2` = 5.4 mm. |
| `cutout_r` | `3.0` | Corner radius of the rectangular floor cutouts. |

---

## Top-level flags in `BlindsFeeder-3DPrinting.scad`

| Variable | Default | Description |
|----------|---------|-------------|
| `debug_view` | `true` | Passed to `BlindsFeeder` as `debug`. Shows the cover open in preview. **Set `false` before exporting STL.** |
| `label_view` | `false` | When `true`: renders only the label plate (for OCR setup in OpenPNP). When `false`: renders tray + cover. |
| `render_feeder` | `true` | Whether to generate the feeder geometry. Set `false` when exporting holder only. |
| `render_holder` | `false` | Whether to generate the holder geometry. Set `true` to export holder. Both are independent; `Build-STLs.bat` exports them separately. |

---

## Workflow summary

```
For a new tape:                      For a new holder size:
  1. Measure tape (EIA-481-C)           1. Set render_holder=true in
  2. Define TapeDefinition(...)            BlindsFeeder-3DPrinting.scad
  3. Add LaneDefinition to             2. OR edit feeder_length/feeder_width
     arrayed_tape_lanes                   at top of BlindsFeeder-Holder.scad
  4. Preview with debug_view=true         for stand-alone render
  5. Set debug_view=false
  6. Run Build-STLs.bat
  7. Slice in Bambu Studio (green PETG, detect thin walls ON)
```

---

## EIA-481-C standard pocket positions (reference)

Pocket centre distance from tape edge = `(tape_width − 1) × 0.5 + sprocket_dist`

| tape_width | pocket centre from edge |
|-----------|------------------------|
| 8 mm | 4.25 mm |
| 12 mm | 6.75 mm |
| 16 mm | 8.75 mm |
| 24 mm | 12.75 mm |
