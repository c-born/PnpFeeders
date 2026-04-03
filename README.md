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
| `BlindsFeeder-3DPrinting.scad` | Component-specific tape/tray definitions and lane layouts for our inventory (R1206, SOT23, SOIC-8, microSD, etc.) |
| `PCBHolder.scad` | New: parametric tray for holding bare PCBs at the same surface height (10.85 mm) as the feeders, so the camera stays in focus across the whole rail |
| `Build-STLs.bat` | Batch export to combined 3MF or fallback STLs via OpenSCAD CLI |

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
