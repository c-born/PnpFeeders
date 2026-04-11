# OpenPNP BlindsFeeder — Local Customisation

Parametric OpenSCAD files for 3D-printed SMD component feeders and PCB trays
used with a [PandaPlacer](https://github.com/openpnp/openpnp) pick-and-place
machine running [OpenPNP](http://openpnp.org).

## Attribution

The core BlindsFeeder library (`BlindsFeeder-Library.scad`) and the original
holder design (`BlindsFeeder-Holder.scad`) were created by
**makr** (makr@makr.zone), Copyright © 2019–2020, and are part of the
[OpenPNP project](https://github.com/openpnp/openpnp).

Original documentation:
<https://github.com/openpnp/openpnp/wiki/BlindsFeeder>

This repository contains local modifications and extensions to that work,
released under the same licence (GNU GPL v3 or later).

## What This Repo Adds

| File | Description |
|------|-------------|
| `BlindsFeeder-3DPrinting.scad` | Example tape/tray definitions and lane layouts — see note below |
| `PCBHolder.scad` | Parametric tray for holding bare PCBs at the same surface height (10.85 mm) as the feeders, keeping the camera in focus across the whole rail |
| `DAV_PP_Feeder_Support.3dm/.3mf` | Rhino source and print-ready 3MF for the rail support bracket — see below |
| `Build-STLs.bat` | Batch export to combined 3MF or fallback STLs via OpenSCAD CLI |

> **Note on component definitions:** The tape types and lane layouts in
> `BlindsFeeder-3DPrinting.scad` are included as working examples of how to use
> the library — not as a reference inventory. The specific components (SOT23
> devices, R1206 values, SOIC-8 parts, microSD trays, etc.) are simply the ones
> that happened to be loaded on this particular machine. Treat them as
> illustration; define your own `TapeDefinition` and `LaneDefinition` entries
> for your actual components.

## Rail Support Bracket

`DAV_PP_Feeder_Support` is a push-fit bracket designed to snap into the 20 mm
T-slot aluminium extrusion rails of the PandaPlacer, providing additional
support for the feeder trays along their length.

Three print variants are included:

| File | Use |
|------|-----|
| `DAV_PP_Feeder_Support.3mf` | Standard mid-span support |
| `DAV_PP_Feeder_Support_End.3mf` | End-of-rail variant |
| `DAV_PP_Feeder_Support_rail.3mf` | Rail-only section |

The Rhino 3D source (`DAV_PP_Feeder_Support.3dm`) is included if you need to
modify the design for a different rail profile or spacing.

## Hardware

- **Pick-and-place:** PandaPlacer (OpenPNP)
- **Printer:** Bambu P1S
- **Filament:** Bright green PETG (required — OpenPNP uses it as a green-screen fiducial)
- **Rail mounting:** M3 flat-head screws, 180 mm rail centre spacing

## Building / Rendering

Requires [OpenSCAD Nightly](https://openscad.org/downloads.html) installed at
`C:\Program Files\OpenSCAD (Nightly)\openscad.exe`.

**Preferred — combined 3MF (feeder + holder as separate objects):**
```
Build-STLs.bat
```

**PCB holder STL:**
```
"C:\Program Files\OpenSCAD (Nightly)\openscad.exe" -o PCBHolder.stl PCBHolder.scad
```

**Slicer settings (Bambu Studio):**
- Layer height: 0.2 mm
- Enable *Detect thin walls*
- All feeder components on one filament (green PETG) — avoids a purge tower

## Licence

Copyright © 2019–2020 makr@makr.zone (original BlindsFeeder library and holder)
Copyright © 2024–2026 c-born (local modifications, `PCBHolder.scad`, build scripts)

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

See [LICENSE](LICENSE) for the full licence text.
