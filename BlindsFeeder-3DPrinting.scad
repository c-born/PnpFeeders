/*
 * Copyright (C) 2019-2020 makr@makr.zone
 *
 * This 3D printed feeder is inteded to be used together with the "BlindsFeeder" feeder in OpenPNP.
 *
 * This file is part of OpenPnP.
 *
 * OpenPnP is free software: you can redistribute it and/or modify it under the terms of the GNU
 * General Public License as published by the Free Software Foundation, either version 3 of the
 * License, or (at your option) any later version.
 *
 * OpenPnP is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even
 * the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General
 * Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along with OpenPnP. If not, see
 * <http://www.gnu.org/licenses/>.
 *
 * For more information about OpenPnP visit http://openpnp.org
 */

debug_view    = true;
label_view    = false;
render_feeder = true;   // set false to suppress the feeder (e.g. to export holder only)
render_holder = false;  // set true to also render the matching holder

// Include the BlindsFeeder Library.
// To learn the details about available parameters, please read the extensive comments in the library file.
// The library also defines some 3D printing constants that you might want to tune along with some advice
// how to setup your slicer.
include <BlindsFeeder-Library.scad>
use    <BlindsFeeder-Holder.scad>

// All dimensions in Millimeters.

// ── Tape definitions ──────────────────────────────────────────────────────────
// Read the extensive comments in the library file for all available parameters.

tape0402 = TapeDefinition(
    tape_width=8,
    tape_thickness=0.5,
    pocket_pitch=2,
    pocket_width=2.25,
    tape_play=-0.03,
    cover_play=0.08);

tape0603 = TapeDefinition(
    tape_width=8,
    tape_thickness=1.1,
    pocket_pitch=4,
    pocket_width=2.5,
    tape_play=-0.0,
    cover_play=0.05);

tape1206 = TapeDefinition(
    tape_width=8,
    tape_thickness=0.8,
    pocket_pitch=4,
    pocket_width=3.5,
    tape_play=-0.0,
    cover_play=0.05);

notape1206 = TapeDefinition(
    tape_width=8,
    tape_thickness=.2,
    pocket_portrusion=0.8,
    pocket_pitch=4,
    pocket_width=3.5,
    pocket_length=2.1,
    tape_play=-0.0,
    cover_play=0.05,
    sprocket_thorns=0);

tapeSOT3 = TapeDefinition(
    tape_width=8,
    tape_thickness=0.4,
    pocket_portrusion=1.6,
    pocket_pitch=4,
    pocket_width=3.1,
    //pocket_length=3.6,
    tape_play=0.05,
    cover_play=0.05,
    blinds=false);

tape12mm = TapeDefinition(
    tape_width=12,
    tape_thickness=0.4,
    pocket_portrusion=1.2,
    pocket_pitch=8,
    pocket_width=5,
    tape_play=0.1,
    cover_play=0.05,
    sprocket_thorns=2);

// Tape for Crystal
tape12mmX = TapeDefinition(
    tape_width=12,
    tape_thickness=0.3,
    pocket_portrusion=0.9,
    pocket_pitch=4,
    pocket_width=5,
    tape_play=0.1,
    cover_play=0.05,
    sprocket_thorns=2);

trayQLPF64 = TapeDefinition(
    tape_width=16,
    tape_thickness=1.6,
    pocket_pitch=16,
    pocket_width=12.1,
    pocket_length=12.1,
    tape_play=0.1,
    cover_play=0.05,
    blinds=false,
    sprocket_thorns=0);

// ── Feeder parameters ─────────────────────────────────────────────────────────
// Extracted as variables so BlindsFeeder_width/length can compute holder dimensions.

tape_length          = 100;
margin_length_begin  = 20;

arrayed_tape_lanes = [

    // Our pocket resistor lanes
    LaneDefinition(1, notape1206,   ["R1206","51"]),
    LaneDefinition(1, notape1206,   ["R1206","150"]),
    LaneDefinition(1, notape1206,   ["R1206","2K"]),
    LaneDefinition(1, notape1206,   ["R1206","2K2"]),
    LaneDefinition(1, notape1206,   ["R1206","15K"]),
    LaneDefinition(1, notape1206,   ["R1206","750K"]),

    LaneDefinition(1, notape1206,   ["R1206","10K"]),
    LaneDefinition(1, notape1206,   ["R1206","100K"]),

    // Our tape lanes
/*
    LaneDefinition(1, tape1206,   ["R1206-51"]),
    LaneDefinition(1, tape1206,   ["R1206-750K"]),

    LaneDefinition(1, tape12mmX,   ["X1206-32.7kHz"]),
    LaneDefinition(1, tapeSOT3,   ["SOT23-BAT54S"]),
*/

    // Reference Examples
//  LaneDefinition(1, tape0402,   ["R0402-1K"]),
//  LaneDefinition(1, tape0402,   ["R0402-100K"]),
//  LaneDefinition(1, tape0603,   ["C0603-10uF"]),
//  LaneDefinition(1, tape1206,   ["1206-tape"]),
//  LaneDefinition(1, tapeSOT3,   ["SOT23_HV-\\","DMN24H3D5L"]),
//  LaneDefinition(1, trayQLPF64, ["C1810_HV-\\", "4.7nF"]),
];

// ── Render feeder ─────────────────────────────────────────────────────────────
if (render_feeder)
    rotate([0, 0, 180]) BlindsFeeder(
        tape_length         = tape_length,
        margin_length_begin = margin_length_begin,
        arrayed_tape_lanes  = arrayed_tape_lanes,
        label  = label_view,
        tray   = (!label_view),
        cover  = (!label_view),
        debug  = debug_view
    );

// ── Render matching holder (optional) ─────────────────────────────────────────
// Export separately — see Build-STLs.ps1 to generate both files in one step.
if (render_holder)
    BlindsFeederHolder(
        feeder_length = BlindsFeeder_length(tape_length, margin_length_begin),
        feeder_width  = BlindsFeeder_width(arrayed_tape_lanes)
    );
