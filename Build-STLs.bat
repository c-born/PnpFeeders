@echo off
setlocal
rem ── Set the path to your OpenSCAD executable ──────────────────────────────
rem    Common locations:
rem      "C:\Program Files\OpenSCAD\openscad.exe"          (stable release)
rem      "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" (nightly build)
rem    Or just:  set OPENSCAD=openscad   (if openscad is on your PATH)
set OPENSCAD="C:\Program Files\OpenSCAD (Nightly)\openscad.exe"
rem ──────────────────────────────────────────────────────────────────────────
set SRC=BlindsFeeder-3DPrinting.scad

echo Exporting combined 3MF (feeder + holder as separate objects)...
%OPENSCAD% -o BlindsFeeder-Combined.3mf -D "debug_view=false" -D "render_feeder=true" -D "render_holder=true" -O export-3mf/color-mode=model -O export-3mf/material-type=color %SRC%
if not errorlevel 1 goto done

echo 3MF export failed - falling back to separate STLs...
echo Exporting feeder STL...
%OPENSCAD% -o BlindsFeeder-3DPrinting.stl -D "debug_view=false" -D "render_feeder=true" -D "render_holder=false" %SRC%
if errorlevel 1 (echo FAILED: feeder STL & goto end)

echo Exporting holder STL...
%OPENSCAD% -o BlindsFeeder-Holder.stl -D "render_feeder=false" -D "render_holder=true" %SRC%
if errorlevel 1 (echo FAILED: holder STL & goto end)

:done
echo Done.
:end
pause
