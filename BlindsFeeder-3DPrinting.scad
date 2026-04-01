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
 
/* [Feeder Select] */
// Which feeder to render
feeder = "left"; // [left, right, bottom]

/* [Render Options] */
debug_view    = false;
label_view    = false;
render_feeder = true;
render_holder = false;

/* [Feeder Geometry] */
// Feeder tray floor thickness (default library value is 0.4mm = 2 layers).
// Increase if tapes bow the feeder upward under load.
feeder_floor_t = 2.0;
// Fixed outer Y size of the feeder (mm). Set to 0 for auto-size.
// When set, side margins expand to fill the target — holder stays valid when
// lanes change. Warning if lanes are too wide to fit. Minimum margin = 5mm.
feeder_target_width = 0;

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
    
tape1206p = TapeDefinition(
    tape_width=8,
    tape_thickness=0.2,
    pocket_pitch=4,
    pocket_width=3.5,
    tape_play=-0.0,
    cover_play=0.05);    
    
    // 220uF cap. No blinds due to width - we can fix later
tape1411p = TapeDefinition(
    tape_width=8,
    tape_thickness=0.46,
    pocket_portrusion=1.1,
    pocket_pitch=4,
    pocket_width=4.15,
    //pocket_length=3.55,
    blinds=false,
    tape_play=-0.0,
    cover_play=0.05);

    // PTC Fuse
tape1206ptc = TapeDefinition(
    tape_width=8,
    tape_thickness=0.3,
    pocket_portrusion=1.5,
    pocket_pitch=4,
    pocket_width=4.2,
    tape_play=-0.0,
    cover_play=0.05); 

    // microSD
tapeuSD = TapeDefinition(
    tape_width=32,
    tape_thickness=0.45,
    pocket_portrusion=2.55,
    pocket_pitch=20,
    pocket_width=18.2,
    tape_play=-0.0,
    cover_play=0.05,
    pick_length=14); 
    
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

tapeSOT23 = TapeDefinition(
    tape_width=8,
    tape_thickness=0.4,
    pocket_portrusion=1.6,
    pocket_pitch=4,
    pocket_width=3.2,
    tape_play=0.05,
    cover_play=0.05,
    sprocket_thorns=2,
    pick_length=3.2);  // SOT23 body along tape: auto-sizes blinds opening to ~3mm

tapeSOT23_5 = TapeDefinition(
    tape_width=8,
    tape_thickness=0.4,
    pocket_portrusion=1.6,
    pocket_pitch=4,
    pocket_width=3.62,
    //blinds=false,
    tape_play=0.05,
    cover_play=0.05,
    sprocket_thorns=2,
    pick_length=3.2);
    
tapeSOT23_6 = TapeDefinition( // Currently same as _5
    tape_width=8,
    tape_thickness=0.4,
    pocket_portrusion=1.6,
    pocket_pitch=4,
    pocket_width=3.62,
    //blinds=false,
    tape_play=0.05,
    cover_play=0.05,
    sprocket_thorns=2,
    pick_length=3.2);
    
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

traySOIC8 = TapeDefinition(
      tape_width=8,
      tape_thickness=0.2,
      pocket_portrusion=1.67,  // SOIC-8 body height
      pocket_pitch=8,
      pocket_width=5.3,        // body width 5mm + 0.3 play
      pocket_length=6.3,       // body length 6mm + 0.3 play
      //blinds=false,
      pick_length = 6.7,
      tape_play=0.0,
      cover_play=0.05,
      sprocket_thorns=0,
      center_pocket=true,
      cover_lead=1.0);
  
    // microSD
trayuSD = TapeDefinition(
    tape_width=20,
    tape_thickness=0.0,
    pocket_portrusion=1.7,
    pocket_pitch=20,
      pocket_width=16.5,       
      pocket_length=14.2,     
      //blinds=false,
      pick_length = 14.6,
      tape_play=0.0,
      cover_play=0.05,
      sprocket_thorns=0,
      center_pocket=true,
      cover_lead=1.0);   // thickens solid cover strip before first blind hole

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

tape_length          = 100; // Overridden in UI customizer!
margin_length_begin  = 20;

//arrayed_tape_lanes = [

    // Our pocket resistor lanes
/*
    LaneDefinition(1, notape1206,   ["R1206","51"]),
    LaneDefinition(1, notape1206,   ["R1206","150"]),
    LaneDefinition(1, notape1206,   ["R1206","2K"]),
    LaneDefinition(1, notape1206,   ["R1206","2K2"]),
    LaneDefinition(1, notape1206,   ["R1206","15K"]),
    LaneDefinition(1, notape1206,   ["R1206","750K"]),

    LaneDefinition(1, notape1206,   ["R1206","10K"]),
    LaneDefinition(1, notape1206,   ["R1206","100K"]),
*/
//================ Real ones here as tested =========
    // Our tape lanes
left_lanes = [
    // Resistors
    LaneDefinition(1, tape1206,   ["R1206","51"]),
    LaneDefinition(1, tape1206,   ["R1206","150"]),    
    LaneDefinition(1, tape1206,   ["R1206","2K"]),
    LaneDefinition(1, tape1206,   ["R1206","2K2"]),
    LaneDefinition(1, tape1206,   ["R1206","15K"]),    
    LaneDefinition(1, tape1206,   ["R1206","750K"]),

    // Capacitors
    LaneDefinition(1, tape1206,    ["C1206","18pF"]),  
    LaneDefinition(1, tape1206,    ["C1206","470pF"]),  
    LaneDefinition(1, tape1206,    ["C1206","0.1uF"]),  

    LaneDefinition(1, tape1411p,   ["C1411","220uF"]),

    // Xtal
    LaneDefinition(1, tape12mmX,   ["X1206","32.7kHz"]),
    
    LaneDefinition(1, tape1206ptc,    ["FUSE"])
    
];
right_lanes = [
    // Discrete Semis
    LaneDefinition(1, tapeSOT23,    ["SOT23","BAT54S"]),
    LaneDefinition(1, tapeSOT23,    ["SOT23","Z2.4V"]),
    LaneDefinition(1, tapeSOT23,    ["SOT23","BSS123"]),    
    LaneDefinition(1, tapeSOT23,    ["SOT23","BSS84"]),
    
    // ICs   
    LaneDefinition(1, tapeSOT23_6,    ["SOT23-6","MSN74LVC2G34"]),   
    LaneDefinition(1, tapeSOT23_6,    ["SOT23-6","741G332DBVR"]),   
    LaneDefinition(1, tapeSOT23,      ["SOT23","MAX6102"]),   
    LaneDefinition(1, tapeSOT23_5,    ["SOT23-5","MCP73832"]),   
    LaneDefinition(1, tapeSOT23_5,    ["SOT23-5","MIC5219"]),

    // Other
    //LaneDefinition(1, tapeuSD,    ["uSD","microSD"])
    LaneDefinition(1, traySOIC8,    ["SOIC8","MCP3422"]),
    LaneDefinition(1, trayuSD,     ["uSD","microSD"])
];

bottom_lanes = [
    // TODO: define bottom feeder lanes (Probably trays!)
    LaneDefinition(1, tapeSOT23,    ["8-SOIC","MCP3422"]),   
    LaneDefinition(1, tapeSOT23,    ["8-SOIC","ESP-12F"]),   
     LaneDefinition(1, tapeSOT23,    ["SC20","SC20260N"]), 
    
    LaneDefinition(1, tapeSOT23,    ["RESET"]),
    LaneDefinition(1, tapeSOT23,    ["IDC"]),
];
// ===============================================

    // Reference Examples
//  LaneDefinition(1, tape0402,   ["R0402-1K"]),
//  LaneDefinition(1, tape0402,   ["R0402-100K"]),
//  LaneDefinition(1, tape0603,   ["C0603-10uF"]),
//  LaneDefinition(1, tape1206,   ["1206-tape"]),
//  LaneDefinition(1, tapeSOT3,   ["SOT23_HV-\\","DMN24H3D5L"]),
//  LaneDefinition(1, trayQLPF64, ["C1810_HV-\\", "4.7nF"]),
//];

  // ── Resolved parameters ────────────────────────────────────────────────────────
  arrayed_tape_lanes =
      feeder == "left"   ? left_lanes   :
      feeder == "right"  ? right_lanes  :
      feeder == "bottom" ? bottom_lanes :
      [];
      
// ── Width resolution ──────────────────────────────────────────────────────────
// BlindsFeeder_width(lanes, wall_width=1, margin_width=0) gives lanes-only width.
_lanes_width   = BlindsFeeder_width(arrayed_tape_lanes, 1, 0);
_auto_margin   = 5;  // library default — top margin (with fiducials) stays fixed
_top_margin    = _auto_margin;
_bottom_margin = (feeder_target_width > 0)
    ? max(_auto_margin, feeder_target_width - _lanes_width - _top_margin)
    : _auto_margin;
_eff_width     = (feeder_target_width > 0)
    ? feeder_target_width
    : BlindsFeeder_width(arrayed_tape_lanes);
// Warning if lanes + top margin already exceed target width.
_dummy_w = (feeder_target_width > 0 && feeder_target_width - _lanes_width - _top_margin < _auto_margin)
    ? echo(str("WARNING: lanes (", _lanes_width, " mm) too wide for feeder_target_width ",
               feeder_target_width, " mm — bottom margin would be < ", _auto_margin, " mm"))
    : 0;

// ── Render feeder ─────────────────────────────────────────────────────────────
if (render_feeder)
    rotate([0, 0, 180]) BlindsFeeder(
        tape_length          = tape_length,
        margin_length_begin  = margin_length_begin,
        arrayed_tape_lanes   = arrayed_tape_lanes,
        floor_thickness      = feeder_floor_t,
        margin_width         = _top_margin,
        margin_width_end     = _bottom_margin,
        label  = label_view,
        tray   = (!label_view),
        cover  = (!label_view),
        debug  = debug_view
    );

// ── Render matching holder (optional) ─────────────────────────────────────────
// Export separately — see Build-STLs.bat to generate both files in one step.
// A different color makes Bambu Studio treat it as a separate object in 3MF export.
if (render_holder)
    translate([margin_length_begin + 10, 0, 0])
    BlindsFeederHolder(
        feeder_length = BlindsFeeder_length(tape_length, margin_length_begin),
        feeder_width  = _eff_width,
        lip_h         = 1.0 + (feeder_floor_t - layer_height*2),
        clearance     = 0.1
    );
