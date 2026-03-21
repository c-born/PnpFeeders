@echo off
setlocal
set OPENSCAD="C:\Program Files\OpenSCAD (Nightly)\openscad.exe"
set SRC=BlindsFeeder-3DPrinting.scad

echo Exporting feeder STL...
%OPENSCAD% -o BlindsFeeder-3DPrinting.stl -D "debug_view=false" -D "render_feeder=true" -D "render_holder=false" %SRC%
if errorlevel 1 (echo FAILED: feeder & goto end)

echo Exporting holder STL...
%OPENSCAD% -o BlindsFeeder-Holder.stl -D "render_feeder=false" -D "render_holder=true" %SRC%
if errorlevel 1 (echo FAILED: holder & goto end)

echo Done.
:end
pause
