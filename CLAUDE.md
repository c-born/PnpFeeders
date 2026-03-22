# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

OpenSCAD parametric library for 3D-printable **BlindsFeeder** components used with [OpenPNP](http://openpnp.org) pick-and-place machines. Feeders hold cut SMD component tape strips with a sliding cover and are recognized by OpenPNP via computer vision (green screen fiducials + optional OCR labels).

This is a local customization of the upstream OpenPNP BlindsFeeder design, adapted for use with a **Bambu P1S** printer and our specific component inventory. Track changes against upstream: https://github.com/openpnp/openpnp/wiki/BlindsFeeder

## Rendering / Building

OpenSCAD is installed at `C:\Program Files\OpenSCAD (Nightly)\openscad.exe`.

**Preferred workflow — combined 3MF via `Build-STLs.bat`:**
```
Build-STLs.bat
```
Double-click or run from cmd. Attempts to export `BlindsFeeder-Combined.3mf` (feeder + holder as separate objects). Falls back to individual STLs if the 3MF export fails.

**Or export combined 3MF from the OpenSCAD IDE:**
1. Set `render_feeder = true` and `render_holder = true` in `BlindsFeeder-3DPrinting.scad`.
2. Set `debug_view = false`.
3. In OpenSCAD: **Edit → Preferences → Export**, set:
   - *Color mode* → **Use colors from model and color scheme** (default)
   - *Export colors as* → **Color** (not "Base material")
4. F6 render, then **File → Export → Export as 3MF**.

**Export feeder STL only:**
```bash
"C:\Program Files\OpenSCAD (Nightly)\openscad.exe" -o BlindsFeeder-3DPrinting.stl -D "debug_view=false" BlindsFeeder-3DPrinting.scad
```

**Export holder STL only:**
```bash
"C:\Program Files\OpenSCAD (Nightly)\openscad.exe" -o BlindsFeeder-Holder.stl -D "render_feeder=false" -D "render_holder=true" BlindsFeeder-3DPrinting.scad
```

GUI shortcuts: `F5` preview, `F6` full render.

## Importing into Bambu Studio

When opening `BlindsFeeder-Combined.3mf` in Bambu Studio, it will offer to assign filament colours to the different model components (feeder tray, cover strips, holder).

**To avoid a Purge Tower** (which wastes filament and time):
1. When Bambu Studio prompts to assign colours, **set all components to the same filament** (green PETG).
2. After import, select all objects and use **Right-click → Split to Objects** (or the equivalent toolbar button).
3. Bambu Studio now treats each component (tray, each cover strip, holder) as a separate placeable object — arrange on the plate as needed.
4. Because all components share one filament, no purge tower is generated.

**Printer:** Bambu P1S
**Filament:** Bright green PETG (required — OpenPNP uses it as a green-screen fiducial)
**Layer height:** 0.2mm
**Critical slicer setting:** "Detect thin walls" must be enabled

Note: `BlindsFeeder-Library.scad` contains slicer advice tuned for Prusa MK3/PrusaSlicer — adapt these notes for Bambu Studio when relevant.

## File Structure

| File | Role |
|------|------|
| `BlindsFeeder-Library.scad` | Core parametric library — all modules, parameters, and geometry. Full parameter docs are in the comments here. |
| `BlindsFeeder-3DPrinting.scad` | **Edit this** to generate feeders — defines tape specs and lane layouts for our components. |

## Architecture

The library uses OpenSCAD arrays as pseudo-structs (no native classes):

- **`TapeDefinition(...)`** — Describes one tape format: width, thickness, pocket pitch/width/length, protrusion, fit tolerances (`tape_play`, `cover_play`), sprocket thorns, and cover style. Returns an array accessed via `get_*()` functions.
- **`LaneDefinition(count, tape, labels)`** — Pairs a `TapeDefinition` with OCR label strings for one or more lanes.
- **`BlindsFeeder(...)`** — Top-level module generating the full feeder array geometry. Key parameters:
  - `tape_length` — mm, use multiples of 4mm for OpenPNP compatibility
  - `margin_length_begin` — extra length at start for OCR label zone
  - `arrayed_tape_lanes` — array of `LaneDefinition()` calls
  - `label` / `tray` / `cover` / `debug` — booleans to selectively render sub-components

## Workflow for New/Modified Feeders

1. Edit `BlindsFeeder-3DPrinting.scad`.
2. Define a `TapeDefinition` matching the component tape spec (EIA-481-C dimensions).
3. Add `LaneDefinition` entries to `arrayed_tape_lanes` with part labels.
4. Use `debug_view=true` at the top to inspect geometry; set `false` before printing.
5. F6 render → Export STL → slice in Bambu Studio → print in green PETG.

## Key Parameters & Notes

- All dimensions in **millimeters**.
- `tape_play` / `cover_play` are per-side fit tolerances; negative tightens the fit.
- `blinds=false` — disables mechanical cover (for tray-style open pockets).
- `sprocket_thorns=0` — disables sprocket hole protrusions (used for pocket-style lanes without tape).
- `pocket_length=0` — use for standard embossed tapes; non-zero prints compartment walls directly into the feeder.
- The `rotate([0,0,180])` on the main call orients the feeder correctly for the print bed.
- Commented-out `LaneDefinition` examples at the bottom of the config file are reference for common sizes (0402, 0603, 1206, SOT23, QLFP64 tray).

## Our Component Definitions

Current active lanes in `BlindsFeeder-3DPrinting.scad` use `notape1206` (pocket-style, no tape) for R1206 resistors: 51Ω, 150Ω, 2K, 2K2, 15K, 750K, 10K, 100K.
