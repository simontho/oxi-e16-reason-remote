-- ==============================================================
-- OXI E16 Remote 1.1 for Reason
--
-- A Reason Remote control surface for the OXI E16 (OXI Instruments /
-- OXI E16 Remote). It drives the E16's host-control Remote mode over
-- SysEx: it draws the E16's screen and rings itself, and maps 77 devices
-- (Reason's own and some Rack Extensions) plus a Song page for the
-- transport. In = OXI E16 Port 1, Out = OXI E16 Port 2.
--
-- Unofficial: not made or supported by OXI Instruments.
-- Copyright (c) 2026 Simon Ho. MIT license (see LICENSE).
-- https://github.com/simontho/oxi-e16-reason-remote
--
-- What the E16 shows (v8 draws the screen itself, in pixel mode):
--   header: device name (8; fewer on pages 10-12: head_line), page name, page number ("Thor     Main 1");
--           "Song     Main 1" on the Song page ("Song Pin Main 1" while
--           pinned); VERSION_HEADER with no
--           device in focus and no Reason Document block in the map
--   cells:  4-character labels of the mapped parameters (LABELS), in
--           our own 5x7 font (always the name, never the value); a
--           filled cell (black text on white) marks the last knob
--           touched and any other touched in the last TOGETHER_MS (two
--           hands turning at once); none after a device or page change;
--           on device pages a 1-pixel outline round each run of 2+ touching
--           knobs of one panel section (SECTIONS, outline_keys; OUTLINES),
--           none on the Song page or in the Shift overlay
--   rings:  the values, in the color of the knob's function (v9.1: one of
--           8 groups, from the remotable's name: GROUP_RULES), one brightness
--           (brightest channel RING_TOP); the patch knob (Select Patch
--           Delta) in the device's color, a knob no rule covers in the
--           device's color dimmed; bipolar where the map sets the Bi mode;
--           unmapped knobs dark
--   1 s after a turn: the header shows the short name and Reason's
--           value text ("F1 Freq  2.1kHz"); after a push, ON / OFF; after a
--           turn of the patch knob, the patch name
--   Shift held: the page names on knobs 1-n (the current page filled, its
--           ring at full, the others and EXIT dimmed), each page knob in its
--           page's main group color (v9.5: page_ring; none: the device's
--           color), EXIT on 16, header "<device> PG p/n";
--           Song on 15 (filled while the Song page shows); Pin on 14 whenever
--           the map has the Reason Document block (mint: full and filled while
--           pinned, dimmed otherwise); on the Song page the header is VERSION_HEADER
--
-- The Song page: Reason's transport
-- from the map's Reason Document block, on the Transport Rotary / Button
-- items (no device scope maps them). It shows whenever no device scope
-- matches (no device in focus, or one the map doesn't know), and Shift +
-- push 15 brings it over any device (again: back to the device's page).
-- Shift + push 14 pins it (1.1 f1): while pinned, a focus change keeps
-- the Song page (the codec still follows focus behind it), and Shift + 14
-- or Shift + 15 unpins: back to the device now in focus, its page 1 if
-- focus changed while pinned, otherwise the page you left (with no mapped
-- device in focus the Song page stays). The pin isn't saved.
-- Two pages (SONG). Push 1 is Play / Stop: Play while stopped, and while
-- playing a press of Stop (Transport Button 32, never shown). Its rings are
-- dark unless engaged: a knob shows its value ring in
-- white for READOUT_MS after its last turn (or while the push under it is
-- held). A state push (SONG_STATE, by remotable name: Play, Record and the
-- toggles) shows only its state: a full ring while on (Play green, Record
-- red, the others white), dark when off. Any other push (Stop, Undo, ...)
-- never shows a state (Reason reports Undo / Redo as on while there is
-- something to undo): white while held and TOGETHER_MS after the release.
-- Mint is the Shift overlay's only.
--
-- Byte facts, tested on an E16 with firmware 1.3.1:
-- every message is F0 00 21 5B 02 01 06 <cmd> ... F7.
--   55 enter (ACK back: 06 53)   00 exit (back to where it was)
--   04 rings: 7-byte records knob, R, G, B, amount hi7, lo7, bipolar
--   08 rectangle: x, y, w, h, then ceil(w/8) bytes a row, MSB = the
--      leftmost pixel. The first pixel command switches the screen to
--      the pixel buffer; the firmware draws nothing over it. Replies
--      53 ACK / 54 NACK + 6 packed bytes: command, status, x, y, w, h
--      (in 1-3 ms). v8 never sends 03 labels: that brings back the
--      firmware's own layout and its fixed slot-1 fill.
--   payloads 7-bit packed: per group of up to 7 bytes, a mask byte
--   first (bit j = top bit of byte j), then the bytes & 7F.
--   input (Port 1, ch 1): CC 1-16 relative (1-63 up, 65-127 down),
--   pushes note 0-15 (released with 80), Shift note 16. The E16 has
--   no way out of Remote mode on its own: Shift + push 16 sends exit.
--
-- Sending the screen: 17 regions (the header band and 16 cells); a
-- changed region goes out as one rectangle, one at a time (the next
-- after the reply, or after DISPLAY_WAIT_MS), cells before the header
-- (a fill moves at once), and the rings ahead of the rectangle in each
-- delivery. More than BANDS_OVER
-- changed regions, a fresh enter, a lost link or the late redraw send
-- the whole picture as 8 band rectangles of 128 x 8.
--
-- ITEMS (the same names as v6.4, so its map carries over):
--   1-127 Rotary 1-127 (delta in, value 0-127 out, modes Uni / Bi)
--   128-191 Button 1-64 (button in, value out)
--   192-207 Scene 1-16 PC (the device scope: the SCOPES key)
--   208-271 Button 1-64 Latch (value in and out; the codec toggles)
--   272 Title (text: map it to "Device Name" for the header; the mixer
--       channel maps it to "Channel Name")
--   273 Device (value out, fixed; its mode names a device beyond v6.4's 16:
--       the map's v8-only tail gives each new scope one line
--       "Map<TAB>Device<TAB><TAB>Select Patch Delta<TAB><TAB>Grain")
--   274-305 Transport Rotary 1-32 (as Rotary), 306-337 Transport Button 1-32
--       (as Button): mapped only in the Reason Document scope (the Song page)
--   338-401 Rotary 128-191 (as Rotary 1-127), 402-529 Button 65-192 (as
--       Button 1-64, no Latch twins): v9.1's capacity step, for the map's
--       tail only (up to 12 pages and 12 push banks; v6.4 has neither)
--
-- The patch knob (v9.1): a scope maps Select Patch Delta on knob 16 and
-- Patch Name on its ID line. A turn sends at most one step a message (the
-- E16 accelerates to 8), so each detent is one patch.
--
-- CONTROLS in Remote mode:
--   knob n on page p drives Rotary 16*(p-1)+n (pages 1-12)
--   push n on page p drives Button 16*(b-1)+n and its Latch twin (Buttons
--     1-64), b = the page's bank in SCOPES (0 = no buttons on that page,
--     1-9 then A-C for banks 10-12)
--   on the Song page: knob n on page p drives Transport Rotary 16*(p-1)+n,
--     push n Transport Button 16*(p-1)+n (no banks, no Latch)
--   Shift + push 1-n: page    Shift + push 15: the Song page / back (and unpin)
--   Shift + push 14: Pin the Song page / unpin (with the Reason Document block)
--   Shift + push 16: leave Remote mode
--   (back to the E16's scenes until the next device focus change)
--
-- Written in v6.4's Lua subset: no //, %, bit operators, goto or
-- <const>; string functions called as string.x(s).
-- ==============================================================

VERSION_HEADER = "E16 Remote 1.1"
ROTARIES     = 127
BUTTON_BASE  = 128
SCENE_BASE   = 192
LATCH_BASE   = 208
TITLE_ITEM   = 272
DEVICE_ITEM  = 273
TROT_BASE    = 274      -- Transport Rotary 1-32 (the Song page's knobs)
TBUT_BASE    = 306      -- Transport Button 1-32 (its pushes)
SONG_PAGES   = 2        -- Transport items 1-32
SONG_KNOB    = 15       -- Shift + push 15: the Song page
PIN_KNOB     = 14       -- Shift + push 14: Pin the Song page (1.1 f1)
ROT2_BASE    = 338      -- Rotary 128-191 (v9.1: the tail's pages 9-12)
BUT2_BASE    = 402      -- Button 65-192 (v9.1: the tail's banks 5-12)
MAX_PAGES    = 12       -- the overlay's page knobs 1-12
MAX_ROTARY   = 191      -- page 12 knob 16 has no item
MAX_BUTTON   = 192
BANK_CHARS   = "0123456789ABC"   -- a bank string's characters, bank 0-12
PATCH_REMOTABLE = "Select Patch Delta"
PLAY_REMOTABLE = "Play"   -- the Song page's push 1: Play while stopped, Stop while playing
STOP_REMOTABLE = "Stop"   -- Transport Button 32: pressed by push 1, never shown
PATCH_LABEL  = "Patch"  -- the patch knob's cell (5 characters: fits a 32-pixel cell)
PREV_REMOTABLE = "Select Previous Patch"   -- v9.1 feedback: a Previous / Next pair on knobs 15 / 16
NEXT_REMOTABLE = "Select Next Patch"       -- becomes one patch knob on 16 (Polytone; Europa until map v2.3.0)
KEEPALIVE_MS = 3000     -- resend enter while active (a power-cycled E16 comes back)
LINK_LOST_MS = 4500     -- an ACK after a longer gap means the E16 lost its screen
ACK_WAIT_MS  = 300      -- draw this long after enter even without an ACK
REDRAW_MS    = 1500     -- after a fresh enter, everything again (a popup may hide the first draw)
READOUT_MS   = 1000     -- the header's value readout after the last turn or push
TOGETHER_MS  = 250      -- knobs touched this recently stay filled beside the last one
REGION_GAP_MS = 40      -- the header goes out at most once per 40 ms (unless urgent)
DISPLAY_WAIT_MS = 100   -- the next rectangle after its reply, or after this long
BANDS_OVER   = 8        -- more changed regions than this: the 8 bands instead
OUTLINES     = true     -- outlines round runs of 2+ knobs of one panel section (SECTIONS) on device pages
SHIFT_NOTE   = 16
RING_TOP     = 5        -- a device color's brightest channel (v7: 40, v8.0: 12, v8.1: 10, v8.2: 7)
SUM_CAP      = 1.5      -- a color's channel sum is held to SUM_CAP x RING_TOP
OVERLAY_DIM  = 0.5      -- the Shift overlay: the other pages' rings and EXIT (the current page at full)
DEFAULT_RGB  = { 0, 40, 40 }   -- cyan: a device with no scope row (flat)
EXIT_RGB     = { 40, 0, 0 }    -- flat

HDR = { 240, 0, 33, 91, 2, 1, 6 }  -- F0 00 21 5B 02 01 06

-- Devices beyond v6.4's 16, by the Device item's mode: one word each, letters and digits, unique; mode 1 "None" (what
-- Reason gives a Device line with no mode) means generic. Only ever append:
-- the map refers to the names, and tools/remotemap_check.py checks that each
-- name but None is used by exactly one scope of the map's v8-only tail.
DEVICE_MODES = { "None", "Grain", "Polytone", "ID8", "Objekt", "Mimic", "Redrum",
                 "NN19", "Ring5", "Multiplex", "Bassline",
                 "ChordSeq", "DualArp", "Euclid", "DrumSeq",
                 "Matrix", "Sidechain", "Bead5", "Screenprint",
                 "Klang", "RandomTool", "ScalesChords", "PolyStep", "NoteEcho", "NoteTool",  -- v1.1 Batch 1
                 "Rytmik", "MIDIOut", "GainTool", "Pulsar", "Mixer142",  -- v1.1 Batch 2
                 "RV7000", "Scream4", "Echo", "Pulveriser", "BV512", "Neptune",  -- v1.1 Batch 3
                 "MClassEQ", "MClassImg", "MClassComp", "MClassMax", "RV7", "DDL1", "D11",
                 "ECF42", "CF101", "PH90", "UN16", "COMP01", "PEQ2",  -- v1.1 Batch 4
                 "Audiomatic", "ChanDyn", "ChanEQ", "MasterComp", "Quartet", "Sweeper",
                 "Synchronous", "GuitarAmp", "BassAmp", "StereoTool",  -- v1.1 Batch 5
                 "RPG8", "LineMixer", "Master" }  -- v1.1 Batch 6
-- the modes both ways, None left out: index -> name and name -> name
DEVICE_KEY = {}
for i = 2, table.getn(DEVICE_MODES) do
  DEVICE_KEY[i] = DEVICE_MODES[i]
  DEVICE_KEY[DEVICE_MODES[i]] = DEVICE_MODES[i]
end

-- Per device scope, keyed by its Scene N PC item (as v6.4's map sets it), or
-- for the map's tail by its Device mode name:
--   page names (4 characters each, one per mapped page; tools/remotemap_check.py
--   checks the count against the map), button bank per page (0 = none; 1-9, then
--   A-C for 10-12; past the string's end: none; v6.4's 16 use banks 0-4 only),
--   ring color R, G, B as ratios (written at max 40; scaled to RING_TOP),
--   after each device's front panel in Reason.
-- v1.1 (D2): every RING_TOP 5 color is taken, so a new device takes its family's
-- color, its anchor device's from 1.0 (the header names the device); 1.0's rows keep theirs
FAMILY_RGB = {   -- v1.1 (Decision 2): a family's device color, its anchor device's
  IN = { 30, 22, 40 },   -- Instruments: ID8's lilac
  FX = { 40, 20, 0 },   -- Effects: Ripley's orange
  PL = { 12, 4, 40 },   -- Players: Chord Sequencer's periwinkle
  UT = { 30, 35, 40 },   -- Utilities and mixers: the mixer strip's light blue-gray
}

SCOPES = {
  [1]  = { "Main Osc Mod Vel",                     "1230", {  0, 40, 34 } },  -- SubTractor (teal)
  [2]  = { "Main Osc Mods Seq Note Vel Gate Crv1 Crv2", "123455555", { 40,  0, 40 } },  -- Thor (purple to pink: magenta at the center)
  [3]  = { "Main Osc1 Osc2 Osc3 Mix Mod Mtrx FX",    "01234506", { 40,  0,  4 } },  -- Europa (dark red)
  [4]  = { "Lvl Dcy DMDc Tone Ptch Snd1 Snd2 Bus",  "11112334", { 40, 26,  6 } },  -- Kong (ochre)
  [5]  = { "Main OscA OscB Mod Vel",                    "12345", { 14, 40,  0 } },  -- Malstrom (green)
  [6]  = { "Main Osc Env",                         "012", { 40, 14,  0 } },  -- Monotone (burnt orange)
  [7]  = { "Gen Env",                              "00", {  0, 12, 40 } },  -- Macro (blue)
  [8]  = { "Main Mod Loop",                        "123", { 40, 16,  8 } },  -- Dr.REX
  [9]  = { "Main",                                  "1", {  8, 40, 28 } },  -- NN-XT (seafoam)
  [10] = { "Main",                                  "0", {  0, 20, 40 } },  -- BI (blue)
  [11] = { "Ch1 Ch1+ Ch2 Ch2+ Ch3 Ch3+ Ch4 Ch4+ Ch5 Ch5+ Ch6 Ch6+",     "123456789ABC", { 40, 38,  0 } },  -- EDS06s (yellow)
  [12] = { "Main Mix Mod",                         "10200000", {  0, 30, 40 } },  -- Alligator
  [13] = { "Main Dly FX Mod Dest Amt",              "12340000", { 40, 20,  0 } },  -- Ripley (orange)
  [14] = { "1-16 17+",                              "12000000", { 20, 20, 40 } },  -- Combinator
  [15] = { "Inpt Dyn EQ Send",                      "12340000", { 30, 35, 40 } },  -- Mixer channel strip (a light blue-gray)
  [16] = { "Main Voic",                             "12000000", {  0, 40, 12 } },  -- BeatMap (green)
  ["Grain"]    = { "Main Smpl Grn Env LFO FX FX2 M1-4 M5-8", "012034500", { 23, 35, 40 } },  -- light baby blue (v9.4: mod rows)
  ["Polytone"] = { "Main OscA OscB Env",                "1230", { 40, 32, 22 } },  -- warm white
  ["ID8"]      = { "Main",                          "1", { 30, 22, 40 } },  -- lilac (Batch 1)
  ["Objekt"]   = { "Main Exc Modl Obj1 O1+ Obj2 O2+ LFO M1-4 M5-8 FX FX2", "123000040056", { 40, 10, 20 } },  -- rose (v9.4: 12 pages)
  ["Mimic"]    = { "Main S1 S2 S3 S4 S5 S6 S7 S8 S1+", "0123456780", { 30, 40,  0 } },  -- lime (v9.4: a page per slot)
  ["Redrum"]   = { "Main Ptn Step 1-2 3-4 5-6 7-8 9-10", "12345678", { 40,  6,  0 } },  -- red (v9.4: 2 drums a page)
  ["NN19"]     = { "Main Osc Mod",                  "120", { 10,  0, 40 } },  -- indigo (Batch 2)
  ["Ring5"]    = { "Main Mod",                      "01",       { 26,  0, 40 } },  -- violet (v9.1: pushes on Mod only)
  ["Multiplex"] = { "Main Gate",                    "11000000", { 40, 30,  0 } },  -- amber
  ["Bassline"] = { "Main P1 P2 P3 P4 P5 P6 P7 P8",  "123456789", {  0, 40, 24 } },  -- jade (v9.1: a page per pattern)
  ["ChordSeq"] = { "Main P1-4 P5-8",                "123",      { 12,  4, 40 } },  -- periwinkle (Batch 3; v9.1: a row per pattern)
  ["DualArp"]  = { "Main Keys",                     "11000000", { 40,  0, 20 } },  -- hot pink
  ["Euclid"]   = { "Main Hit1 Vel1 Vel2",           "12340000", {  0, 40,  0 } },  -- green
  ["DrumSeq"]  = { "Main Lane Ptn",                      "12000000", { 40, 12, 12 } },  -- salmon
  ["Matrix"]   = { "Main",                          "10000000", { 40,  8, 16 } },  -- raspberry (Batch 4)
  ["Sidechain"] = { "Main SC",                      "12000000", { 16, 40, 16 } },  -- sage
  ["Bead5"]    = { "Main Amt",                      "10000000", { 24,  8, 40 } },  -- orchid
  ["Screenprint"] = { "Main Mrph P1 P2 P3 P4 P5 P6 P7 P8", "1222222222", { 19, 32, 40 } },  -- sky (1, 3, 3): a page per pattern
  -- v1.1 Batch 1 (family colors, D2)
  ["Klang"]        = { "Main Env FX", "102", FAMILY_RGB.IN },  -- Klang Tuned Percussion, Instruments
  ["RandomTool"]   = { "Main Rng", "12", FAMILY_RGB.PL },  -- Random Tool, Players
  ["ScalesChords"] = { "Main", "1", FAMILY_RGB.PL },  -- Scales & Chords, Players
  ["PolyStep"]     = { "Main P1-4 P5-8", "1", FAMILY_RGB.PL },  -- PolyStep Sequencer (Reason+), Players
  ["NoteEcho"]     = { "Main Step", "12", FAMILY_RGB.PL },  -- Note Echo, Players
  ["NoteTool"]     = { "Main Xtra", "12", FAMILY_RGB.PL },  -- Note Tool, Players
  -- v1.1 Batch 2
  ["Rytmik"]       = { "Main 1-4 5-8 1-4+ 5-8+ Cut", "012000", FAMILY_RGB.IN },  -- Rytmik Drum Machine, Instruments
  ["MIDIOut"]      = { "Main CV C0 C16 C32 C48 C64 C80 C96 C112", "1", FAMILY_RGB.UT },  -- MIDI Out Device, Utilities and mixers
  ["GainTool"]     = { "Main", "1", FAMILY_RGB.UT },  -- Gain Tool, Utilities and mixers
  ["Pulsar"]       = { "Main Env", "12", FAMILY_RGB.UT },  -- Pulsar Dual LFO, Utilities and mixers
  ["Mixer142"]     = { "Lvl Pan Bass Trbl Ax1 Ax2 Ax3 Ax4", "12300008", FAMILY_RGB.UT },  -- Mixer 14:2, Utilities and mixers
  -- v1.1 Batch 3
  ["RV7000"]       = { "Main", "1", FAMILY_RGB.FX },  -- RV7000 MkII Advanced Reverb, Effects
  ["Scream4"]      = { "Main", "1", FAMILY_RGB.FX },  -- Scream 4 Sound Destruction Unit, Effects
  ["Echo"]         = { "Main ColM", "12", FAMILY_RGB.FX },  -- The Echo, Effects
  ["Pulveriser"]   = { "Main Mod", "12", FAMILY_RGB.FX },  -- Pulveriser, Effects
  ["BV512"]        = { "Main 1-16 17+", "1", FAMILY_RGB.FX },  -- BV512 Vocoder, Effects
  ["Neptune"]      = { "Main", "1", FAMILY_RGB.FX },  -- Neptune Pitch Adjuster and Voice Synth, Effects
  -- v1.1 Batch 4
  ["MClassEQ"]     = { "Main", "1", FAMILY_RGB.FX },  -- MClass Equalizer, Effects
  ["MClassImg"]    = { "Main", "1", FAMILY_RGB.FX },  -- MClass Stereo Imager, Effects
  ["MClassComp"]   = { "Main", "1", FAMILY_RGB.FX },  -- MClass Compressor, Effects
  ["MClassMax"]    = { "Main", "1", FAMILY_RGB.FX },  -- MClass Maximizer, Effects
  ["RV7"]          = { "Main", "0", FAMILY_RGB.FX },  -- RV-7 Digital Reverb, Effects
  ["DDL1"]         = { "Main", "1", FAMILY_RGB.FX },  -- DDL-1 Digital Delay Line, Effects
  ["D11"]          = { "Main", "0", FAMILY_RGB.FX },  -- D-11 Foldback Distortion, Effects
  ["ECF42"]        = { "Main", "0", FAMILY_RGB.FX },  -- ECF-42 Envelope Controlled Filter, Effects
  ["CF101"]        = { "Main", "1", FAMILY_RGB.FX },  -- CF-101 Chorus/Flanger, Effects
  ["PH90"]         = { "Main", "1", FAMILY_RGB.FX },  -- PH-90 Phaser, Effects
  ["UN16"]         = { "Main", "0", FAMILY_RGB.FX },  -- UN-16 Unison, Effects
  ["COMP01"]       = { "Main", "0", FAMILY_RGB.FX },  -- COMP-01 Compressor, Effects
  ["PEQ2"]         = { "Main", "1", FAMILY_RGB.FX },  -- PEQ-2 Two Band Parametric EQ, Effects
  -- v1.1 Batch 5
  ["Audiomatic"]   = { "Main", "0", FAMILY_RGB.FX },  -- Audiomatic Retro Transformer, Effects
  ["ChanDyn"]      = { "Main", "1", FAMILY_RGB.FX },  -- Channel Dynamics, Effects
  ["ChanEQ"]       = { "Main", "1", FAMILY_RGB.FX },  -- Channel EQ, Effects
  ["MasterComp"]   = { "Main", "1", FAMILY_RGB.FX },  -- Master Bus Compressor, Effects
  ["Quartet"]      = { "Main FtGr", "0", FAMILY_RGB.FX },  -- Quartet Chorus Ensemble, Effects
  ["Sweeper"]      = { "Main Mod", "12", FAMILY_RGB.FX },  -- Sweeper Modulation Effect, Effects
  ["Synchronous"]  = { "Main DlRv", "12", FAMILY_RGB.FX },  -- Synchronous Timed Effect Modulator, Effects
  ["GuitarAmp"]    = { "Main", "1", FAMILY_RGB.FX },  -- Softube Guitar Amp, Effects
  ["BassAmp"]      = { "Main", "1", FAMILY_RGB.FX },  -- Softube Bass Amp, Effects
  ["StereoTool"]   = { "Main", "1", FAMILY_RGB.FX },  -- Stereo Tool, Effects
  -- v1.1 Batch 6
  ["RPG8"]         = { "Main Ptn", "12", FAMILY_RGB.PL },  -- RPG-8 Monophonic Arpeggiator, Players
  ["LineMixer"]    = { "Main Aux", "1", FAMILY_RGB.UT },  -- Line Mixer 6:2, Utilities and mixers
  ["Master"]       = { "Main Send FX", "102", FAMILY_RGB.UT },  -- Master Section (Main Mixer), Utilities and mixers
}
-- SECTIONS (v1.1 b8): what the outlines draw. Per scope key 16 letters a page (knobs 1-16, page after
-- page): cells of one panel section share a letter, "." is an empty cell, the patch knob or a page
-- that is one section. A scope or page past the end has no outline. Checked by gate M.
SECTIONS = {
  [1] = "FFFEEEEEAAAAGGM.AAAABBBBPPXXNNNRVVMMMMMMAABBABBBVVVVVVVVVWWWXWEE",
  [2] = "PRRMFFFFAAAAGG..O..MO..MO..MSSGGLLDDMMMMEEEEFFGGRRTTOSS",
  [3] = "FFFFFFFMAAAAAAA.PPPWSSMMFFHHUUUUPPPWSSMMFFHHUUUUPPPWSSMMFFHHUUUUAAVVBBVVCCV.....EEEEAAAABBBBCCCCAAEEBBFFCCGGDDHHTTTTDDDDRRRMMMMM",
  [5] = "EEEEAAAEBBBPSSM.MMGGPPPPEEEE....MM.GPPPPEEEE....AAAAAAAABBBBBBBBPVVVPVVV.W...WWW",
  [6] = "FFFVFFFAAAAALL..OOOPO.OPOO.POOO.EEEEE.CDWWCD..CD",
  [8] = "FFFEEEEEAAAALLM.OOOTWWWPVVVBLLLLSSSSSSSS",
  [9] = "FF.MAAADWXX",
  ["Grain"] = "FFFMFFF.AAAAAAA.SS..SSSLPPPPOOOOGGGGJFFFJHHHC...ABCDABCDVVVVV...AAAABBBBCCCC....MMMMMQQQTTTTO...DDDDD.CC..CCRRRRAAAABBBBCCCCDDDDAAAABBBBCCCCDDDD",
  ["Polytone"] = "FFLLFFFCAAAARR..AAAABBBBXX..MMM.AAAABBBB..FFMM..MM.SFFFF",
  ["ID8"] = "WC.PCC.PCC.V",
  ["Objekt"] = "XABCIABC..BCMMV.IIIIIIIINNNNEEEEPPP.GGGGGGGGUUDDCPD.CPDDMMMT.MMTITTPLKKKOCC.....CPD.CPDDMMMT.MMTITTPLKKKOCC.....AAAABBBBCCCEVVVVAAAABBBBCCCCDDDDAAAABBBBCCCCDDDDQQQQQ..OTTTTCCCCDDDDDEEERRR..RR",
  ["Mimic"] = "PLLMSSSSSSSVCEE.SSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXSSPPFFFFAAAAGGXXFFFAEEEELLLLP.QQ",
  ["Redrum"] = "DDDDDDDDDD.MPPP.SSEEPPPPPPPP....................AAAAAAAABBBBBBBBAAAAAAAABBBBBBBBAAAAAAAABBBBBBBBAAAAAAAABBBBBBBBAAAAAAAABBBBBBBB",
  ["NN19"] = "FFFEEEEEAAAAK.M.KKOOKKOOLLOOLLRWXXXXWWWWWVVVVV",
  ["Klang"] = "I..MPPPPFFFFFFA.FFFFAAAAWWWB....DDRRDDRRDD.R",
  ["Rytmik"] = "DDMMRRRMCCMM.MM.ABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDEFGHEFGH",
  [7] = "PG..PGGGP.G.VVV.F.EMFFEM..EM...M",
  [10] = "PPPMYVVVHHHHW",
  [11] = "WPPPEE..FFF.DDD.RR..DDD.LLLLOOO.WPPPEE..FFF.DDD.RR..DDD.LLLLOOO.WPPPEE..FFF.DDD.RR..DDD.LLLLOOO.WPPPEE..FFF.DDD.RR..DDD.LLLLOOO.WPPPEE..FFF.DDD.RR..DDD.LLLLOOO.WPPPEE..FFF.DDD.RR..DDD.LLLLOOO",
  [12] = "HHHHBBBBLLLLAAA.HHHHBBBBLLLLMMMMPPPXEEEXDDDXLLHH",
  [13] = "DDDDFFFFSSSSOO..DDDDOOPWKK..LLLLNNNNTTT.GGG.EEEEAAAABBBBFFFFMXXXAAA.BBB.FFF.XXX.AAA.BBB.FFF.XXX",
  [15] = "IFFWRRRRRR..LL..CCC.GGGG........ABCDABCD.BC.....AAAAAAAA",
  [16] = "DDDDMMMRTT......KKK.SSS.HHH.PPP",
  ["Ring5"] = "TTTTTMM.EEEEV...LLWWLLWW",
  ["Multiplex"] = "PPPPGGGGNNNNKK..GGGGEEEE...E",
  ["Bassline"] = "TTTORRRRRRRR....AABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSSAABBACCBAABBSSSS",
  ["ChordSeq"] = "................AAAABBBBCCCCDDDDAAAABBBBCCCCDDDD",
  ["DualArp"] = "AAAAAAAPBBBBBBB.AAA.AAA.BBB.BBB",
  ["Euclid"] = "S...KKEETTT.NN",
  ["DrumSeq"] = "................KKKKKKKK........ABCDABCDEFGHEFGH",
  ["Matrix"] = "TR..BBBB",
  ["Sidechain"] = "MEEEREEEDTTTV...SSS.CCCCXX",
  ["Bead5"] = "GGGGGGMMIISSQ.T",
  ["Screenprint"] = "GGGGPFFAMXXK....................DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS...DDDDDDDDSSSSS",
  ["RandomTool"] = "CCRRPPPPVVVLS...PPP.VVV.LLL",
  ["ScalesChords"] = "KKCCCCCC",
  ["PolyStep"] = "T..P............AAA.BBB.CCC.DDD.AAA.BBB.CCC.DDD",
  ["NoteEcho"] = "SS.V...V",
  ["NoteTool"] = "KKVVPPPOWWWLMRS.CCCCCC..LRH",
  ["MIDIOut"] = "BPCA.PC..PC.....AABBCCDDEEFFGGHH",
  ["GainTool"] = "IIII.IIIOOOO.OO",
  ["Pulsar"] = "AAAMAAAMBBB.BBB.EE.KTTTTSS",
  ["Mixer142"] = "CCCCCCCCCCCCCC.M................................................SSSSSSSSSSSSSSR.SSSSSSSSSSSSSSR.SSSSSSSSSSSSSSR.SSSSSSSSSSSSSSR",
  ["RV7000"] = "MMMMSSSSSSSSE",
  ["Scream4"] = "DDDDCCC.BBBBM",
  ["Echo"] = "DDFFDDFFM.O.M.O.CCMMCCMM",
  ["Pulveriser"] = "SD.FSDFF..O...O.TTTTF..TFFFF",
  ["BV512"] = "BEEE.SSW",
  ["Neptune"] = "BVST.VST..SS.FMM",
  ["MClassEQ"] = "ABCDABCDABCD",
  ["MClassImg"] = "WWWS",
  ["MClassComp"] = "ICC.EEO",
  ["MClassMax"] = "ILLOS",
  ["RV7"] = "RRRRW",
  ["DDL1"] = "TTFPW",
  ["ECF42"] = "FFFFEEEEM",
  ["CF101"] = "DDLL",
  ["PH90"] = "FFFRMB",
  ["UN16"] = "VVW",
  ["PEQ2"] = "AAA.BBB",
  ["Audiomatic"] = "GPT...OO",
  ["ChanDyn"] = "ICCCGG..GGGM",
  ["ChanEQ"] = "ABCDABCDHBCLG",
  ["MasterComp"] = ".CC.ICCM...W",
  ["Quartet"] = "CCCCCCSEBBBBBB..FFFFFF..GGGGGGG",
  ["Sweeper"] = "FFFFPPPPP..WTTV.MMMMLLLLEEEEEEE",
  ["Synchronous"] = "DDFFD.FF..W.L.M.DDD.DDD.RR..RR",
  ["GuitarAmp"] = "A..CKKKKKKK",
  ["BassAmp"] = "A..CKKKKKK",
  ["StereoTool"] = "WFF",
  ["RPG8"] = "VAAAVAAA",
  ["LineMixer"] = "CCCCCCRMPPPPPP",
  ["Master"] = "CCCICCCIIIIIMOOO................RRRRRRRRPPPPPPPP",
}
-- cell k (1-16) of page p (1-based): its section letter, or nil
function section_of(key, p, k)
  local s = SECTIONS[key]
  if s == nil then return nil end
  local n = 16 * (p - 1) + k
  local c = string.sub(s, n, n)
  if c == "" or c == "." then return nil end
  return c
end

-- the cells' labels: LABELS (at the end of this file, written by tools/remote_labels.py),
-- by scope key and remotable name; a name it lacks shows Reason's shortest name

-- header names for scopes whose remote info has no "Device Name" (the mixer
-- channel's Title is its "Channel Name": this is only the fallback)
FIXED_NAMES = { [8] = "Dr.REX", [15] = "Mixer Ch", ["Polytone"] = "Polytone", ["Master"] = "Master" }

-- The Song page (the map's Reason Document block; not in SCOPES, whose string
-- keys are DEVICE_MODES names): page names, flat color (written at max 40),
-- and the Transport Button whose state ring is red (3 = Record). Mint
-- {8, 40, 8} = (1, 5, 1) at RING_TOP 5.
SONG = { "Main Edit", { 8, 40, 8 }, 3 }
-- Dark unless engaged. The pushes that
-- show their state, by remotable name: G = green (Play), R = red (Record), W = white; the
-- rest (Stop, Rewind, Undo, ...) show none, only a press. A touched knob's value ring is white.
SONG_STATE   = { ["Play"] = "G", ["Record"] = "R", ["Loop On/Off"] = "W", ["Click On/Off"] = "W",
  ["Precount On/Off"] = "W", ["Auto-quantize"] = "W", ["Target Track Mute"] = "W", ["Target Track Solo"] = "W" }
PLAY_RGB     = { 0, 40, 0 }   -- (0, 5, 0)
SONG_ON_RGB  = { 40, 40, 40 } -- (3, 3, 3)

-- page names as arrays, built once
PAGE_NAMES = {}
for s, row in pairs(SCOPES) do
  local t, pos = {}, 1
  while true do
    local a, b = string.find(row[1], "%S+", pos)
    if a == nil then break end
    table.insert(t, string.sub(row[1], a, b))
    pos = b + 1
  end
  PAGE_NAMES[s] = t
end
SONG_NAMES = {}
do
  local pos = 1
  while true do
    local a, b = string.find(SONG[1], "%S+", pos)
    if a == nil then break end
    table.insert(SONG_NAMES, string.sub(SONG[1], a, b))
    pos = b + 1
  end
end

-- Our own 5x7 font, ASCII 32-126 in order, 7 characters a glyph (rows top
-- to bottom), each a row's 5 bits (16 = the leftmost pixel) + 48. Made by
-- probe/remote_pixels.py --lua-font; the test checks it against its frames.
FONT =
  "00000004444404::00000::O:O::4?D>5N4HI248C3<BD8EB=440000024888428422248" ..
  "04E>E40044O4400000<48000O00000000<<11248@@>ACEIA>4<4444>>A1248OO2421A>" ..
  "26:BO22O@N11A>68@NAA>O124888>AA>AA>>AA?12<0<<0<<00<<0<48248@84200O0O00" ..
  "8421248>A12404>AGEG@>>AAOAAANAANAAN>A@@@A>LBAAABLO@@N@@OO@@N@@@>A@GAA?" ..
  "AAAOAAA>44444>72222B<ABDHDBA@@@@@@OAKEEAAAAAIECAA>AAAAA>NAAN@@@>AAAEB=" ..
  "NAANDBA?@@>11NO444444AAAAAA>AAAAA:4AAAEEE:AA:4:AAAA:4444O1248@O>88888>" ..
  "@@84211>22222>4:A0000000000O840000000>1?A?@@FIAAN00>@@A>11=CAA?00>AO@>" ..
  "698L8880?AA?1>@@FIAAA40<444>20622B<@@BDHDB<44444>00JEEAA00FIAAA00>AAA>" ..
  "0NAAN@@0?AA?1100FI@@@00?@>1N88L889600AAAC=00AAA:400AAEE:00A:4:A0AAA?1>" ..
  "00O248O244844244444448442448008E200"


-- ==============================================================
-- ITEMS (contiguous 1..529, ascending: Rotary, Button, Scene, Latch, Title, Device,
-- Transport Rotary, Transport Button, then v9.1's Rotary 128-191 and Button 65-192)
-- ==============================================================

ITEMS = {}
for i = 1, ROTARIES do
  ITEMS[i] = { name = "Rotary " .. i, input = "delta", output = "value", min = 0, max = 127,
    modes = { "Uni", "Bi" } }
end
for i = 1, 64 do
  ITEMS[BUTTON_BASE - 1 + i] = { name = "Button " .. i, input = "button", output = "value", min = 0, max = 1 }
end
for i = 1, 16 do
  ITEMS[SCENE_BASE - 1 + i] = { name = "Scene " .. i .. " PC", output = "value", min = i - 1, max = i - 1 }
end
for i = 1, 64 do
  ITEMS[LATCH_BASE - 1 + i] = { name = "Button " .. i .. " Latch", input = "value", output = "value", min = 0, max = 1 }
end
ITEMS[TITLE_ITEM] = { name = "Title", output = "text" }
ITEMS[DEVICE_ITEM] = { name = "Device", output = "value", min = 0, max = 0, modes = DEVICE_MODES }
for i = 1, 16 * SONG_PAGES do
  ITEMS[TROT_BASE - 1 + i] = { name = "Transport Rotary " .. i, input = "delta", output = "value", min = 0, max = 127,
    modes = { "Uni", "Bi" } }
end
for i = 1, 16 * SONG_PAGES do
  ITEMS[TBUT_BASE - 1 + i] = { name = "Transport Button " .. i, input = "button", output = "value", min = 0, max = 1 }
end
for i = ROTARIES + 1, MAX_ROTARY do
  ITEMS[ROT2_BASE - 1 - ROTARIES + i] = { name = "Rotary " .. i, input = "delta", output = "value", min = 0, max = 127,
    modes = { "Uni", "Bi" } }
end
for i = 65, MAX_BUTTON do
  ITEMS[BUT2_BASE - 65 + i] = { name = "Button " .. i, input = "button", output = "value", min = 0, max = 1 }
end

-- the item of Rotary n (1-191) and of Button n (1-192); nil past the last
function rot_item(n)
  if n <= ROTARIES then return n end
  if n <= MAX_ROTARY then return ROT2_BASE - 1 - ROTARIES + n end
  return nil
end
function but_item(n)
  if n <= 64 then return BUTTON_BASE - 1 + n end
  if n <= MAX_BUTTON then return BUT2_BASE - 65 + n end
  return nil
end
-- the inverse of rot_item: an item's Rotary number, nil for any other item
function rot_number(item)
  if item <= ROTARIES then return item end
  if item >= ROT2_BASE and item < BUT2_BASE then return item - ROT2_BASE + 1 + ROTARIES end
  return nil
end
-- a page's push bank: its character in the scope's bank string (0-9, A-C), 0 past the end
function bank_of(row, page)
  local c = string.sub(row[2], page, page)
  if c == "" then return 0 end
  local i = string.find(BANK_CHARS, c, 1, true)
  if i == nil then return 0 end
  return i - 1
end


-- ==============================================================
-- SysEx builders
-- ==============================================================

-- 7-bit pack: append to out, per group of up to 7 bytes a mask then the bytes & 7F.
function pack7(out, data)
  local n = table.getn(data)
  local i = 1
  while i <= n do
    local last = i + 6
    if last > n then last = n end
    local mask, bitv = 0, 1
    for j = i, last do
      if data[j] >= 128 then mask = mask + bitv end
      bitv = bitv * 2
    end
    table.insert(out, mask)
    for j = i, last do
      local b = data[j]
      if b >= 128 then b = b - 128 end
      table.insert(out, b)
    end
    i = last + 1
  end
  return out
end

-- the inverse, of ev[first..last]: a mask byte, then up to 7 bytes it tops up
function unpack7(ev, first, last)
  local out = {}
  local i = first
  while i <= last do
    local mask = ev[i]
    local bitv = 1
    for j = i + 1, math.min(i + 7, last) do
      local b = ev[j]
      if math.floor(mask / bitv) - 2 * math.floor(mask / (bitv * 2)) == 1 then b = b + 128 end
      table.insert(out, b)
      bitv = bitv * 2
    end
    i = i + 8
  end
  return out
end

function sysex(cmd, payload)
  local ev = {}
  for i = 1, table.getn(HDR) do ev[i] = HDR[i] end
  table.insert(ev, cmd)
  if payload ~= nil then pack7(ev, payload) end
  table.insert(ev, 247)
  ev.size = table.getn(ev)
  return ev
end

function enter_msg() return sysex(85) end   -- 55
function exit_msg() return sysex(0) end     -- 00

-- records: array of { knob = 0-15, rgb = { r, g, b } (nil = dark), amount = 0-16383, bi = bool }
function rings_msg(records)
  local data = {}
  for _, r in ipairs(records) do
    local a = r.amount
    if a < 0 then a = 0 end
    if a > 16383 then a = 16383 end
    local hi = math.floor(a / 128)
    local c = r.rgb or { 0, 0, 0 }
    table.insert(data, r.knob)
    for j = 1, 3 do
      local v = c[j]
      if v > 255 then v = 255 end
      table.insert(data, v)
    end
    table.insert(data, hi)
    table.insert(data, a - hi * 128)
    if r.bi then table.insert(data, 1) else table.insert(data, 0) end
  end
  return sysex(4, data)
end

-- the E16's relative value as a signed step: 1-63 up, 65-127 down (127 = -1)
function rel(v)
  if v >= 64 then return v - 128 end
  return v
end

-- the header readout: short name left in 8, value text right in the last 7;
-- an empty value text falls back to Reason's short name-and-value (16) cut to 15
function readout_header(short_name, text, fallback)
  if text == nil or text == "" then
    return string.sub(fallback or "", 1, 15)
  end
  return string.format("%-8s%7s", string.sub(short_name or "", 1, 8), string.sub(text, 1, 7))
end

function is_bi(item)
  local m = remote.get_item_mode(item)
  return m == 2 or m == "Bi"
end

-- text cut to n characters, anything outside 32-126 as a space
function clean(s, n)
  local out = {}
  for i = 1, math.min(string.len(s or ""), n) do
    local b = string.byte(s, i)
    if b < 32 or b > 126 then b = 32 end
    out[i] = b
  end
  return string.char(unpack(out))
end

-- without trailing spaces (a cell label is centered on its length)
function trim_end(s)
  local n = string.len(s)
  while n > 0 and string.byte(s, n) == 32 do n = n - 1 end
  return string.sub(s, 1, n)
end


-- ==============================================================
-- Ring colors (v8 Decision 1; v9.5: no hue sweep)
-- ==============================================================

-- scaled so the brightest channel is RING_TOP, then the channel sum held to
-- SUM_CAP x RING_TOP; a channel non-zero after scaling never rounds to 0
function ring_color(rgb)
  local m = math.max(rgb[1], rgb[2], rgb[3])
  if m <= 0 then return { 0, 0, 0 } end
  local s, t = {}, 0
  for j = 1, 3 do
    s[j] = math.floor(rgb[j] * RING_TOP / m + 0.5)
    t = t + s[j]
  end
  local lim = SUM_CAP * RING_TOP
  if t > lim then
    local f = lim / t
    for j = 1, 3 do
      local n = math.floor(s[j] * f + 0.5)
      if s[j] > 0 and n < 1 then n = 1 end
      s[j] = n
    end
  end
  return s
end

-- a ring color at OVERLAY_DIM (a lit channel keeps at least 1)
function dim(c)
  local out = {}
  for j = 1, 3 do
    local n = math.floor(c[j] * OVERLAY_DIM + 0.5)
    if c[j] > 0 and n < 1 then n = 1 end
    out[j] = n
  end
  return out
end
EXIT_RING = dim(ring_color(EXIT_RGB))
SONG_RING = ring_color(SONG[2])          -- (1, 5, 1)
RED_RING  = ring_color(EXIT_RGB)         -- Record's state ring
PLAY_RING = ring_color(PLAY_RGB)         -- Play's state ring (v9.2)
ON_RING   = ring_color(SONG_ON_RGB)      -- the Song page: a toggle on, a knob or push engaged (v9.2)


-- ==============================================================
-- Ring colors by function
--   A device page's knob takes its group's color, from the remotable's name
--   (remote.get_item_name). GROUP_EXACT first ("Key/Name" = in that scope
--   only), then GROUP_RULES in order, first hit wins: Lua patterns matched
--   with string.find. A leading "<" / trailing ">" is a word edge (Python's
--   \b): the name is padded with a space on each side and the edge is %W.
--   "D" = the patch knob: the device's color; no hit: the device's color
--   dimmed. test/remote_codec_test.lua checks every Rotary line of the map
--   against test/remote_v91_groups.txt.
-- ==============================================================

-- written at max 40, scaled by ring_color (at RING_TOP 5 in brackets)
GROUP_RGB = {
  E = { 40,  4, 20 },   -- Envelope: rose (4,1,3)
  F = {  0,  8, 40 },   -- Filter: blue (0,1,5)
  P = {  0, 40,  0 },   -- Pitch: green (0,5,0)
  O = {  0, 40, 40 },   -- Tone (oscillator, source, timbre): cyan (0,4,4)
  M = { 24,  0, 40 },   -- Modulation: purple (3,0,5)
  L = { 40, 40, 40 },   -- Level: white (3,3,3)
  X = { 40, 14,  0 },   -- Effects: orange (5,2,0)
  S = { 40,  0, 16 },   -- Sequence: pink (5,0,2)
}
GROUP_RING = {}
for g, c in pairs(GROUP_RGB) do GROUP_RING[g] = ring_color(c) end

GROUP_EXACT = { ["Grain Length"] = "O", ["Noise Rate"] = "O", ["Freq"] = "P", ["Synth Bank"] = "O",
  ["Oscillator A Shift"] = "O", ["Oscillator B Shift"] = "O", ["Multiplex/Spread"] = "S",
  -- map v2.4.0 (v9.3): BeatMap's voice notes, Dr.REX's loop-slot knobs
  ["Kick Note"] = "P", ["Snare Note"] = "P", ["Hat Note"] = "P", ["Perc Note"] = "P",
  ["Selected Loop Slot"] = "S", ["Trigger Next Setting"] = "S", ["Notes to Slot"] = "S",
  ["Selected Loop in Editor"] = "S",
  -- v9.4 (the tail: Redrum, Mimic, Grain, Objekt)
  ["Selected Drum"] = "S", ["Edit Accent"] = "S", ["Play Mode"] = "S",
  ["Curve Amt"] = "M", ["Curve Length"] = "M", ["Curve Rate"] = "M", ["Curve Sync Rate"] = "M",
  ["Loop Length 1"] = "O", ["Loop Xfade 1"] = "O" }
-- Screenprint (1.0): a pattern generator, so its knobs are Sequence, but Kit (its note layout) is Pitch
for _, n in ipairs({ "Feel", "Dynamics", "Fill", "Fill Amount", "Gate Amount", "Mutate", "Morph X", "Morph Y" }) do
  GROUP_EXACT["Screenprint/" .. n] = "S"
end
for i = 1, 8 do
  GROUP_EXACT["Screenprint/Bars " .. i] = "S"
  GROUP_EXACT["Screenprint/Rotate " .. i] = "S"
  GROUP_EXACT["Screenprint/Tempo " .. i] = "S"
end
GROUP_EXACT["Screenprint/Kit"] = "P"
-- v1.1 (D5): each new scope's knobs the rules miss or misread, scoped; GROUP_RULES unchanged
-- Batch 1
GROUP_EXACT["Klang/Finetune"] = "P"
GROUP_EXACT["Klang/Instrument"] = "O"
GROUP_EXACT["NoteEcho/Repeats"] = "S"
GROUP_EXACT["NoteTool/Hold Mode"] = "S"
GROUP_EXACT["NoteTool/Max Notes"] = "S"
GROUP_EXACT["NoteTool/Restrict Poly Prio"] = "S"
GROUP_EXACT["NoteTool/Routing Mode"] = "S"
GROUP_EXACT["NoteTool/Scale Velocity"] = "L"
GROUP_EXACT["NoteTool/Velocity Adjust Mode"] = "L"
GROUP_EXACT["NoteTool/Velocity Offset"] = "L"
GROUP_EXACT["PolyStep/P1 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P2 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P3 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P4 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P5 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P6 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P7 Auto Switch"] = "S"
GROUP_EXACT["PolyStep/P8 Auto Switch"] = "S"
GROUP_EXACT["RandomTool/Probability"] = "S"
GROUP_EXACT["RandomTool/Random Chance (Synced)"] = "S"
GROUP_EXACT["RandomTool/Random Length Chance"] = "S"
GROUP_EXACT["RandomTool/Random Length Max"] = "E"
GROUP_EXACT["RandomTool/Random Length Min"] = "E"
GROUP_EXACT["RandomTool/Random Length Set To"] = "E"
GROUP_EXACT["RandomTool/Random Velocity Offset"] = "L"
GROUP_EXACT["ScalesChords/Inversion"] = "P"
GROUP_EXACT["ScalesChords/Notes"] = "P"
-- Batch 2
for i = 1, 8 do GROUP_EXACT["Rytmik/Drum_" .. i .. "_End"] = "E" end
GROUP_EXACT["MIDIOut/Aftertouch"] = "M"
for i = 0, 119 do GROUP_EXACT["MIDIOut/CC " .. i] = "M" end
GROUP_EXACT["MIDIOut/CC Assignment"] = "M"
for i = 2, 8 do GROUP_EXACT["MIDIOut/CC Assignment " .. i] = "M" end
for i = 1, 8 do GROUP_EXACT["MIDIOut/CV Scale " .. i] = "M" end
GROUP_EXACT["MIDIOut/MIDI Channel"] = "S"
GROUP_EXACT["MIDIOut/Program Change"] = "S"
GROUP_EXACT["GainTool/Input Mode"] = "L"
GROUP_EXACT["GainTool/Route"] = "L"
GROUP_EXACT["GainTool/X-Fade"] = "L"
GROUP_EXACT["Pulsar/Keyboard Track"] = "M"
for i = 1, 14 do
  GROUP_EXACT["Mixer142/Channel " .. i .. " Bass Amount"] = "X"
  GROUP_EXACT["Mixer142/Channel " .. i .. " Treble Amount"] = "X"
end
-- Batch 3
GROUP_EXACT["BV512/Shift"] = "F"
GROUP_EXACT["Echo/Diffuse Amount"] = "X"
GROUP_EXACT["Echo/Diffuse Spread"] = "X"
GROUP_EXACT["Echo/Drive Amount"] = "X"
GROUP_EXACT["Echo/Drive Type"] = "X"
GROUP_EXACT["Echo/Envelope"] = "F"
GROUP_EXACT["Echo/Input Mode"] = "X"
GROUP_EXACT["Echo/Roll Enabled"] = "X"
GROUP_EXACT["Echo/Wobble"] = "M"
GROUP_EXACT["Neptune/Catch Zone"] = "P"
GROUP_EXACT["Neptune/Correction Speed"] = "P"
GROUP_EXACT["Neptune/Formant Shift"] = "O"
GROUP_EXACT["Neptune/Pitched Signal Level"] = "L"
GROUP_EXACT["Neptune/Preserve Expression"] = "P"
GROUP_EXACT["Neptune/Vibrato Rate"] = "M"
GROUP_EXACT["Pulveriser/Blend"] = "X"
GROUP_EXACT["Pulveriser/Dirt"] = "X"
GROUP_EXACT["Pulveriser/Peak"] = "F"
GROUP_EXACT["Pulveriser/Squash"] = "X"
GROUP_EXACT["Pulveriser/Tremor Lag"] = "M"
GROUP_EXACT["Pulveriser/Tremor Rate"] = "M"
GROUP_EXACT["Pulveriser/Tremor Waveform"] = "M"
GROUP_EXACT["Pulveriser/Tremor to Frequency"] = "M"
GROUP_EXACT["Pulveriser/Tremor to Volume"] = "M"
GROUP_EXACT["RV7000/Decay"] = "X"
GROUP_EXACT["RV7000/Edit Mode"] = "X"
GROUP_EXACT["RV7000/Soft Knob 1"] = "X"
GROUP_EXACT["RV7000/Soft Knob 2"] = "X"
GROUP_EXACT["RV7000/Soft Knob 3"] = "X"
GROUP_EXACT["RV7000/Soft Knob 4"] = "X"
GROUP_EXACT["RV7000/Soft Knob 5"] = "X"
GROUP_EXACT["RV7000/Soft Knob 6"] = "X"
GROUP_EXACT["RV7000/Soft Knob 7"] = "X"
GROUP_EXACT["RV7000/Soft Knob 8"] = "X"
GROUP_EXACT["Scream4/Body Auto"] = "O"
GROUP_EXACT["Scream4/Body Resonance"] = "O"
GROUP_EXACT["Scream4/Body Scale"] = "O"
GROUP_EXACT["Scream4/Body Type"] = "O"
GROUP_EXACT["Scream4/Cut Hi"] = "X"
GROUP_EXACT["Scream4/Cut Lo"] = "X"
GROUP_EXACT["Scream4/Cut Mid"] = "X"
GROUP_EXACT["Scream4/Damage Control"] = "X"
GROUP_EXACT["Scream4/Damage Type"] = "X"
GROUP_EXACT["Scream4/Parameter 1"] = "X"
GROUP_EXACT["Scream4/Parameter 2"] = "X"
-- Batch 4
GROUP_EXACT["CF101/Modulation Amount"] = "M"
GROUP_EXACT["CF101/Rate"] = "M"
GROUP_EXACT["COMP01/Threshold"] = "X"
GROUP_EXACT["D11/Amount"] = "X"
GROUP_EXACT["D11/Foldback"] = "X"
GROUP_EXACT["MClassComp/Threshold"] = "X"
GROUP_EXACT["MClassEQ/Hi Shelf Frequency"] = "X"
GROUP_EXACT["MClassEQ/Hi Shelf Gain"] = "X"
GROUP_EXACT["MClassEQ/Hi Shelf Q"] = "X"
GROUP_EXACT["MClassEQ/Low Shelf Frequency"] = "X"
GROUP_EXACT["MClassEQ/Low Shelf Gain"] = "X"
GROUP_EXACT["MClassEQ/Low Shelf Q"] = "X"
GROUP_EXACT["MClassEQ/Parametric 1 Frequency"] = "X"
GROUP_EXACT["MClassEQ/Parametric 1 Gain"] = "X"
GROUP_EXACT["MClassEQ/Parametric 1 Q"] = "X"
GROUP_EXACT["MClassEQ/Parametric 2 Frequency"] = "X"
GROUP_EXACT["MClassEQ/Parametric 2 Gain"] = "X"
GROUP_EXACT["MClassEQ/Parametric 2 Q"] = "X"
GROUP_EXACT["MClassImg/Solo Mode"] = "L"
GROUP_EXACT["MClassMax/Soft Clip Amount"] = "X"
GROUP_EXACT["PEQ2/Filter A Freq"] = "X"
GROUP_EXACT["PEQ2/Filter A Gain"] = "X"
GROUP_EXACT["PEQ2/Filter A Q"] = "X"
GROUP_EXACT["PEQ2/Filter B Freq"] = "X"
GROUP_EXACT["PEQ2/Filter B Gain"] = "X"
GROUP_EXACT["PEQ2/Filter B Q"] = "X"
GROUP_EXACT["PH90/Frequency Modulation"] = "M"
GROUP_EXACT["PH90/Rate"] = "M"
GROUP_EXACT["PH90/Split"] = "F"
GROUP_EXACT["PH90/Width"] = "F"
GROUP_EXACT["RV7/Algorithm"] = "X"
GROUP_EXACT["RV7/Damping"] = "X"
GROUP_EXACT["RV7/Decay"] = "X"
GROUP_EXACT["RV7/Size"] = "X"
-- Batch 5
GROUP_EXACT["Audiomatic/Dry Wet"] = "X"
GROUP_EXACT["Audiomatic/Preset"] = "X"
GROUP_EXACT["Audiomatic/Transform"] = "X"
GROUP_EXACT["BassAmp/Amp Switch"] = "O"
GROUP_EXACT["BassAmp/Bass"] = "X"
GROUP_EXACT["BassAmp/Cab Switch"] = "O"
GROUP_EXACT["BassAmp/Drive"] = "X"
GROUP_EXACT["BassAmp/Mid Freq"] = "X"
GROUP_EXACT["BassAmp/Middle"] = "X"
GROUP_EXACT["BassAmp/Treble"] = "X"
GROUP_EXACT["ChanDyn/Gate Range"] = "X"
GROUP_EXACT["GuitarAmp/Amp Switch"] = "O"
GROUP_EXACT["GuitarAmp/Bass"] = "X"
GROUP_EXACT["GuitarAmp/Cab Switch"] = "O"
GROUP_EXACT["GuitarAmp/Gain"] = "X"
GROUP_EXACT["GuitarAmp/Gate"] = "X"
GROUP_EXACT["GuitarAmp/Mid"] = "X"
GROUP_EXACT["GuitarAmp/Poweramp Gain"] = "X"
GROUP_EXACT["GuitarAmp/Treble"] = "X"
GROUP_EXACT["MasterComp/Threshold"] = "X"
GROUP_EXACT["Quartet/BBD Depth"] = "M"
GROUP_EXACT["Quartet/BBD DryWet"] = "X"
GROUP_EXACT["Quartet/BBD Noise"] = "X"
GROUP_EXACT["Quartet/BBD Rate"] = "M"
GROUP_EXACT["Quartet/Chorus Depth"] = "M"
GROUP_EXACT["Quartet/Chorus DryWet"] = "X"
GROUP_EXACT["Quartet/Chorus Rate"] = "M"
GROUP_EXACT["Quartet/Effect Select"] = "X"
GROUP_EXACT["Quartet/FFT Depth"] = "M"
GROUP_EXACT["Quartet/FFT DryWet"] = "X"
GROUP_EXACT["Quartet/FFT End"] = "X"
GROUP_EXACT["Quartet/FFT Size"] = "X"
GROUP_EXACT["Quartet/FFT Start"] = "X"
GROUP_EXACT["Quartet/Grain Density"] = "X"
GROUP_EXACT["Quartet/Grain Depth"] = "M"
GROUP_EXACT["Quartet/Grain DryWet"] = "X"
GROUP_EXACT["Quartet/Grain Jitter"] = "X"
GROUP_EXACT["Quartet/Grain Phase"] = "X"
GROUP_EXACT["Quartet/Grain Size"] = "X"
GROUP_EXACT["Quartet/Stereo Mode"] = "L"
GROUP_EXACT["StereoTool/Frequency"] = "F"
GROUP_EXACT["StereoTool/Low Bypass"] = "F"
GROUP_EXACT["StereoTool/Low Bypass"] = "F"
GROUP_EXACT["StereoTool/Widening"] = "L"
GROUP_EXACT["StereoTool/Widening"] = "L"
GROUP_EXACT["Sweeper/Bandwidth"] = "F"
GROUP_EXACT["Sweeper/DryWet"] = "X"
GROUP_EXACT["Sweeper/Freq"] = "F"
GROUP_EXACT["Sweeper/ModType"] = "M"
GROUP_EXACT["Sweeper/Polarity"] = "M"
GROUP_EXACT["Sweeper/Rate Mod"] = "M"
GROUP_EXACT["Sweeper/Stereo Mode"] = "L"
GROUP_EXACT["Sweeper/Trig Thres"] = "E"
GROUP_EXACT["Sweeper/Type"] = "X"
GROUP_EXACT["Synchronous/DryWet"] = "X"
-- Batch 6
GROUP_EXACT["Master/Ctrl Room FX Select"] = "L"
GROUP_EXACT["Master/Ctrl Room Source"] = "L"
GROUP_EXACT["Master/Threshold"] = "X"
GROUP_EXACT["RPG8/Insert"] = "S"
GROUP_EXACT["RPG8/Mode"] = "S"

GROUP_RULES = {
  -- v9.4: a mod-matrix slot's Source (the "Source$" Sequence rule below is Bassline's)
  { "M", { "^Mod%d+ Source$" } },
  { "D", { "^Select Patch Delta$", "^Select Previous", "^Select Next", "^Preset$", "^Sound$", "^Category$" } },
  -- a group a whole page shares goes before the words its names also contain
  { "S", { "^Pattern Step", "^Step Sequencer", "^Pattern Select", "^Pattern %d+ Steps$", "^Pattern %d+ Rate$",
           "^Pattern %d+ Shuffle$", "^Pattern %d+ Shift$", "Beat Map", "^Hit %d", "Reset", "Direction",
           "Trig MIDI Note", "Sync Division", "Resolution", "Flam", "Playback Mode", "^Rate$", "^Rate %d$",
           "Source$", "Variator" } },
  { "X", { "^LF ", "^LMF ", "^HMF ", "^HF ", "^C ", "^G ", "Noise Position", "Dist Position", "Digital Position",
           "EQ Position", "Ducker Position", "Synced Time", "Time Offset", "Time Multiplier", "^Band Freq",
           "^Band Offset", "Ducking", "Ducker", "Reverb", "Space " } },
  { "F", { "Filter Env Amount", "Filter Env Amt", "Filter Env %d$", "Filter Env2$", "Filter Env Vel",
           "Filter %d Env Amount", "Pass Env" } },
  { "L", { "^Spread$", "Spread Mode" } },
  { "M", { "<LFO", "^Mod%d", "Mod Wheel", "Wheel", "<MW>", "Ext Mod", "External Controller", "Vel Amount",
           "Velocity To", "^Modulator", "Mod Env Dest", "Macro", "Matrix Mod", "Follow", "^Rotary %d+$" } },
  { "E", { "Attack", "Decay", "Sustain", "Release", "^Env ", "Env %d", "Env Delay", "Envelope", "<Hold>",
           "Note Length", "Gate Length", "Drum %d+ Length", "^Length$", "^Threshold$" } },
  -- "Delay" here: an "Env Delay" name was taken by the Envelope rule above
  { "X", { "Delay", "Reverb", "<Dist", "Chorus", "Phaser", "<Comp>", "Comp ", "<EQ>", "<Eq>", "Effect", "Space",
           "Noise Amount", "Noise Character", "Noise High End", "Digital", "Bit Crush", "Rate Crush", "Wobbler",
           "Shaper", "Feedback", "Ping", "Dry%-Wet", "Dry/Wet", "Send", "<Bus", "Threshold", "Ratio" } },
  { "F", { "Filter", "Cutoff", "<Reso>", "<Res>", "Resonance", "Freq", "Lo Cut", "Hi Cut", "Damp", "Brightness",
           "Kbd Track", "Pass " } },
  { "L", { "Osc%d Spread", "Voice Spread", "Pan Spread", "Spread Amount", "Stereo Spread" } },
  { "P", { "Pitch", "Octave", "<Oct>", "Semi", "Tune", "Tuning", "Cent>", "Detune", "Transpose", "Root", "Key>",
           "Key%d", "Portamento", "Glide", "Slide", "Bend", "Minorness", "Note Range", "Scale", "Mirror Note",
           "Remove Bass" } },
  { "S", { "Step", "Shuffle", "Swing", "^Pattern$", "Shift", "Density", "Offset", "Spread", "Arp", "Vary", "Nudge",
           "Source", "Bank", "Humanize", "Run", "Velocity Adjust", "Groove", "^Rate$" } },
  { "L", { "Level", "Volume", "Gain", "<Mix>", "Mix ", "Pan>", "Pan ", "Width", "Amp>", "Amp ", "Output",
           "Velocity", "Voices", "Polyphony" } },
  { "O", { "Osc", "Wave", "Shape", "Index", "Motion", "Harm", "Fold", "Morph", "Structure", "Position", "Model",
           "Grain", "Algorithm", "Engine", "Timbre", "Noise", "Blend", "Count", "Formant", "Jitter", "Impact", "Obj",
           "Modal", "Exciter", "Click", "Tone", "Sample", "Quality", "Size", "Time", "Speed", "Pos>", "XFade",
           "Stretch", "Squeeze", "Rate%-Spacing", "<FM>", "^Mode$" } },
}
-- the word-edge rules as plain Lua patterns on the padded name, built once
for _, rule in ipairs(GROUP_RULES) do
  local pats = rule[2]
  for i = 1, table.getn(pats) do
    local pat, pad = pats[i], false
    if string.sub(pat, 1, 1) == "<" then pat, pad = "%W" .. string.sub(pat, 2), true end
    if string.sub(pat, -1) == ">" then pat, pad = string.sub(pat, 1, -2) .. "%W", true end
    pats[i] = { pat, pad }
  end
end

-- a remotable's group letter (E F P O M L X S), "D" for the patch knob, "-" for no rule
function group_of(name, key)
  local g = GROUP_EXACT[tostring(key) .. "/" .. name] or GROUP_EXACT[name]
  if g ~= nil then return g end
  local padded = " " .. name .. " "
  for _, rule in ipairs(GROUP_RULES) do
    for _, p in ipairs(rule[2]) do
      local s = name
      if p[2] then s = padded end
      if string.find(s, p[1]) ~= nil then return rule[1] end
    end
  end
  return "-"
end

-- the device's own color at RING_TOP (flat cyan with no scope row)
function device_ring(key)
  local row = SCOPES[key]
  if row == nil then return ring_color(DEFAULT_RGB) end
  return ring_color(row[3])
end

-- an item's group and ring color on a device page { name, key, g, rgb }, cached per item
-- while its name and the scope stay
g_grp = {}
function item_group(item, key)
  local name = remote.get_item_name(item) or ""
  local c = g_grp[item]
  if c ~= nil and c.name == name and c.key == key then return c end
  local g = group_of(name, key)
  local rgb = GROUP_RING[g]
  if g == "D" then rgb = device_ring(key)
  elseif rgb == nil then rgb = dim(device_ring(key)) end
  c = { name = name, key = key, g = g, rgb = rgb }
  g_grp[item] = c
  return c
end
function knob_color(item, key) return item_group(item, key).rgb end

-- the main group of a page's 16 group letters: the group most knobs have, a tie to the group whose first knob comes
-- first; the patch knob ("D") and knobs no rule covers ("-") don't count; nil with none
function main_group(gs)
  local count, best, top = {}, nil, 0
  for k = 1, 16 do
    local g = gs[k]
    if g ~= nil and g ~= "D" and g ~= "-" then count[g] = (count[g] or 0) + 1 end
  end
  for k = 1, 16 do                     -- in knob order: of the tied groups, the first one seen wins
    local n = gs[k] and count[gs[k]]
    if n ~= nil and n > top then best, top = gs[k], n end
  end
  return best
end

-- page p's knob color in the Shift overlay: its main group's color, the device's color
-- with no group; cached per page while the scope and the page's 16 remotable names stay
g_pring = {}
function page_ring(key, p)
  local names = {}
  for k = 1, 16 do
    local it = rot_item(16 * (p - 1) + k)
    names[k] = ""
    if it ~= nil and remote.is_item_enabled(it) then names[k] = remote.get_item_name(it) or "" end
  end
  local sig = table.concat(names, "\t")
  local c = g_pring[p]
  if c ~= nil and c.key == key and c.sig == sig then return c.rgb end
  local gs = {}
  for k = 1, 16 do
    if names[k] ~= "" then gs[k] = item_group(rot_item(16 * (p - 1) + k), key).g end
  end
  local g = main_group(gs)
  local rgb = device_ring(key)
  if g ~= nil then rgb = GROUP_RING[g] end
  g_pring[p] = { key = key, sig = sig, rgb = rgb, g = g }
  return rgb
end


-- ==============================================================
-- The pixel canvas (128 x 64) and its regions
--   region 0: the header band, rows 0-10 (text at x 2, y 2)
--   row 11:   a rule (drawn by the bands only)
--   regions 1-16: the cells, 32 x 13 from row 12, 4 rows of 4
-- ==============================================================

W, H = 128, 64
TITLE_H, GRID_Y, CELL_W, CELL_H, BAND_H = 11, 12, 32, 13, 8
BITS = { 128, 64, 32, 16, 8, 4, 2, 1 }

function canvas_clear()
  g_px = {}
  for y = 0, H - 1 do
    local row = {}
    for x = 0, W - 1 do row[x] = 0 end
    g_px[y] = row
  end
  for x = 0, W - 1 do g_px[TITLE_H][x] = 1 end
end

function px_fill(x, y, w, h, v)
  for yy = y, y + h - 1 do
    local row = g_px[yy]
    for xx = x, x + w - 1 do row[xx] = v end
  end
end

function px_text(x, y, s, v)
  for i = 1, string.len(s) do
    local base = (string.byte(s, i) - 32) * 7
    for dy = 0, 6 do
      local bits = string.byte(FONT, base + dy + 1) - 48
      local row = g_px[y + dy]
      local p = 16
      for dx = 0, 4 do
        if math.floor(bits / p) - 2 * math.floor(bits / (p * 2)) == 1 and x + dx < W then
          row[x + dx] = v
        end
        p = p / 2
      end
    end
    x = x + 6
  end
end

-- region r's rectangle: x, y, w, h
function region_rect(r)
  if r == 0 then return 0, 0, W, TITLE_H end
  local k = r - 1
  return (k - 4 * math.floor(k / 4)) * CELL_W, GRID_Y + math.floor(k / 4) * CELL_H, CELL_W, CELL_H
end

-- Outlines: a 1-pixel line round each run of 2+ cells of one panel section (its letter in
-- SECTIONS, not the ring color's group) that touch side by side or above and below, inset 1
-- pixel from the run's outer edges, the outer corners rounded. Each cell's part spans the cell,
-- less 1 pixel on every side with no neighbor of its section (and its corner pixel where two such
-- sides meet); a pixel of that area is on the line when one of its 4 neighbors is outside it, so
-- two sections' lines run 2 pixels apart and a run's inner corners close diagonally. Never: a lone
-- knob, the patch knob, a cell with no section, or a page with one section.
-- A cell's part depends only on which of its 8 neighbors share its section: its outline key.

-- per cell 1-16 of a page's section letters gs[1-16] (nil: none) its outline key: "" (none), or
-- 9 characters, 1 where the cell of the 3 x 3 round it (reading order, itself in the middle)
-- has its section
function outline_keys(gs)
  local g, seen, n, out = {}, {}, 0, {}
  for k = 1, 16 do
    local x = gs[k]
    g[k] = x
    if x ~= nil and not seen[x] then seen[x], n = true, n + 1 end
  end
  for k = 1, 16 do
    out[k] = ""
    local x = g[k]
    if n > 1 and x ~= nil then
      local r0 = math.floor((k - 1) / 4)
      local c0 = k - 1 - 4 * r0
      local t, run = {}, false
      for dr = -1, 1 do
        for dc = -1, 1 do
          local r, c, v = r0 + dr, c0 + dc, "0"
          if r >= 0 and r <= 3 and c >= 0 and c <= 3 and g[4 * r + c + 1] == x then v = "1" end
          if v == "1" and (dr == 0) ~= (dc == 0) then run = true end
          table.insert(t, v)
        end
      end
      if run then out[k] = table.concat(t) end
    end
  end
  return out
end

-- s[1-9]: an outline key's flags; is cell-relative pixel x, y (-1 to 32, -1 to 13: the cell and
-- the row or column round it) inside the run's area
function ol_same(s, r, c)
  if r < 0 or r > 2 or c < 0 or c > 2 then return false end
  return s[3 * r + c + 1]
end
function ol_in(s, x, y)
  local r, c = 1, 1
  if x < 0 then c, x = 0, x + CELL_W elseif x >= CELL_W then c, x = 2, x - CELL_W end
  if y < 0 then r, y = 0, y + CELL_H elseif y >= CELL_H then r, y = 2, y - CELL_H end
  if not ol_same(s, r, c) then return false end
  local L, R, U, D = ol_same(s, r, c - 1), ol_same(s, r, c + 1), ol_same(s, r - 1, c), ol_same(s, r + 1, c)
  local xa, xb, ya, yb = 1, CELL_W - 2, 1, CELL_H - 2
  if L then xa = 0 end
  if R then xb = CELL_W - 1 end
  if U then ya = 0 end
  if D then yb = CELL_H - 1 end
  if x < xa or x > xb or y < ya or y > yb then return false end
  if (x == xa and y == ya and not L and not U) or (x == xb and y == ya and not R and not U)
     or (x == xa and y == yb and not L and not D) or (x == xb and y == yb and not R and not D) then
    return false                         -- a rounded outer corner
  end
  return true
end

-- an outline key's pixels, cell-relative: x1, y1, x2, y2, ... (cached per key)
OL_PX = {}
function outline_pixels(key)
  local p = OL_PX[key]
  if p ~= nil then return p end
  local s = {}
  for i = 1, 9 do s[i] = (string.sub(key, i, i) == "1") end
  p = {}
  for y = 0, CELL_H - 1 do
    for x = 0, CELL_W - 1 do
      if ol_in(s, x, y) and not (ol_in(s, x + 1, y) and ol_in(s, x - 1, y)
                                 and ol_in(s, x, y + 1) and ol_in(s, x, y - 1)) then
        table.insert(p, x)
        table.insert(p, y)
      end
    end
  end
  OL_PX[key] = p
  return p
end

-- draw region r: the header text, or a cell's label (filled: black on white) and, unless
-- filled, its outline (ol: its outline key; nil or "" for none)
function draw_region(r, text, filled, ol)
  local x, y, w, h = region_rect(r)
  px_fill(x, y, w, h, 0)
  if r == 0 then
    px_text(2, 2, text, 1)
    return
  end
  local v = 1
  if filled then
    px_fill(x + 1, y, CELL_W - 2, CELL_H - 1, 1)
    v = 0
  elseif ol ~= nil and ol ~= "" then
    local p = outline_pixels(ol)
    for i = 1, table.getn(p), 2 do g_px[y + p[i + 1]][x + p[i]] = 1 end
  end
  px_text(x + math.floor((CELL_W - (6 * string.len(text) - 1)) / 2), y + 3, text, v)
end

-- the 08 rectangle message of the canvas at x, y, w, h
function rect_msg(x, y, w, h)
  local data = { x, y, w, h }
  for yy = y, y + h - 1 do
    local row = g_px[yy]
    for bx = 0, w - 1, 8 do
      local b = 0
      for j = 0, 7 do
        if bx + j < w and row[x + bx + j] == 1 then b = b + BITS[j + 1] end
      end
      table.insert(data, b)
    end
  end
  return sysex(8, data)
end


-- ==============================================================
-- State
--   g_active    : the codec wants Remote mode (false after Shift + 16)
--   g_entered   : enter sent since the last exit
--   g_page      : 1-12; g_pages: this device's page count (highest mapped Rotary / 16)
--   g_key       : the focused device's SCOPES key: the enabled Scene N PC item
--                 (1-16), else the Device item's mode name, 0 = none (generic)
--   g_title     : the Title item's text ("" when unmapped)
--   g_shift     : Shift held (the page overlay)
--   g_touch     : per knob 1-16 the time it was last turned or pushed (filled for TOGETHER_MS)
--   g_head_ro   : the header readout { item, kind (rotary, button, patch), at }, the last one started
--   g_grp       : per item its group and ring color by function { name, key, g, rgb } (item_group)
--   g_pring     : per page its overlay ring color { key, sig, rgb, g } (page_ring, v9.5)
--   g_last      : the knob (1-16) touched last on this page, 0 = none (its cell stays filled)
--   g_held      : per push note 0-15 the Button item pressed (for its release)
--   g_model     : what the screen should show { title, labels[1-16], fills[1-16] }
--   g_drawn     : per region 0-16 the content drawn in the canvas (a cell's: label, fill and
--                 outline key); g_sent = on the E16
--   g_fly       : the rectangle in flight { x, y, w, h, at, tries, region or band }
--   g_full      : the 8 bands are due; g_band = the band in progress (0-7), g_snap
--                 the regions' content when the bands started
--   g_rings     : per knob 0-15 { rgb, amount, bi }; g_sent_rings = delivered
--   g_song      : the Song page shows (set when no scope matches and by Shift +
--                 15; cleared by a focus change to a device with a scope and by
--                 Shift + 15 again); it needs the Reason Document block (on_song)
--   g_dev_page  : the device page to go back to after Shift + 15 (1 after a focus
--                 change while pinned)
--   g_pin       : the Song page is pinned (Shift + 14): a focus change keeps it; never saved
--   g_lit       : per knob 1-16 on the Song page, the time it was last turned, pressed or
--                 released (its ring is lit for READOUT_MS after it; v9.2)
-- ==============================================================

function reset_state()
  g_active, g_entered, g_dirty = true, false, true
  g_page, g_pages, g_key, g_title, g_shift = 1, 0, 0, "", false
  g_enter_at, g_last_ack, g_acked, g_redraw_at = -1, -1, false, -1
  g_exit_pending = false
  g_touch, g_head_ro, g_held, g_last = {}, nil, {}, 0
  g_lit = {}
  g_model = nil
  g_drawn, g_sent, g_region_at, g_urgent = {}, {}, {}, true
  g_fly, g_full, g_band, g_snap = nil, false, nil, nil
  g_nacks, g_timeouts = 0, 0
  g_rings, g_sent_rings = {}, {}
  g_song, g_dev_page = true, 1           -- no scope yet: the Song page, if the map has one
  g_pin = false
  g_grp, g_pring = {}, {}
  canvas_clear()
end
reset_state()

function remote_init(manufacturer, model)
  remote.define_items(ITEMS)
end

function remote_prepare_for_use()
  reset_state()
  return {}
end

function remote_release_from_use()
  return { exit_msg() }
end

-- the map has the Reason Document block: some Transport item is enabled
function has_doc()
  for i = TROT_BASE, TBUT_BASE + 16 * SONG_PAGES - 1 do
    if remote.is_item_enabled(i) then return true end
  end
  return false
end

-- the Song page shows (without the Document block: v8.8's blank grid)
function on_song()
  return g_song and has_doc()
end

function count_pages()
  local top = 0
  if on_song() then
    for i = 1, 16 * SONG_PAGES do
      if remote.is_item_enabled(TROT_BASE - 1 + i) then top = i end
    end
  else
    for n = 1, MAX_ROTARY do
      if remote.is_item_enabled(rot_item(n)) then top = n end
    end
  end
  g_pages = math.ceil(top / 16)
  if g_pages < 1 then g_pages = 1 end      -- no device: the overlay still shows page 1 and EXIT
end

function device_name()
  if g_title ~= "" then return g_title end
  return FIXED_NAMES[g_key] or "OXI E16"
end

-- the header: the device name, cut to leave room for the right part in the screen's 15
-- characters (8 while the right part is 6, as up to 9 pages; v9.4: 10-12 pages take 7 or 8)
function head_line(name, right)
  local w = 14 - string.len(right)
  return string.format("%-" .. w .. "s %s", string.sub(name, 1, w), right)
end

function page_name(p)
  local t = PAGE_NAMES[g_key]
  if on_song() then t = SONG_NAMES end
  if t ~= nil and t[p] ~= nil then return t[p] end
  return "P" .. p
end

function cancel_readout()
  g_touch, g_head_ro, g_lit = {}, nil, {}
end

-- a device or page change: no readout and no filled cell
function clear_touch()
  cancel_readout()
  g_last = 0
end

-- the header's readout text (15 characters) of one { item, kind }
function readout_text(ro)
  local item = ro.item
  local sn = remote.get_item_short_name(item) or ""
  if ro.kind == "button" then
    local word = "OFF"
    if (remote.get_item_value(item) or 0) >= 0.5 then word = "ON" end
    return readout_header(sn, word, nil)
  end
  if ro.kind == "patch" then
    -- the patch knob: the patch name (Select Patch Delta's text), else the ID line's (Patch Name)
    local t = remote.get_item_text_value(item) or ""
    if t == "" then t = id_text() end
    if t ~= "" then return t end
  end
  return readout_header(sn, remote.get_item_text_value(item), remote.get_item_short_name_and_value(item))
end

-- rebuild the model, the canvas and g_rings from Reason's state (page, overlay or readout)
function build_state(now)
  for k, t in pairs(g_lit) do
    if now - t >= READOUT_MS then g_lit[k] = nil end   -- every span is <= READOUT_MS (v9.2)
  end
  local labels, fills, title, gs = {}, {}, "", {}
  local p0 = g_page - 1
  local song = on_song()
  if g_shift then
    -- the page overlay: page names on 1-n (current filled, its ring at full, the others dimmed),
    -- Song on 15 (filled while it shows; none when it is all there is), EXIT on 16
    local pin_ok = has_doc()
    local doc = song or (g_key ~= 0 and pin_ok)
    for k = 1, 16 do
      local lab, ring, fill = "", { amount = 0 }, false
      if k <= g_pages and k <= MAX_PAGES then
        lab = page_name(k)
        local c = SONG_RING
        if not song then c = page_ring(g_key, k) end
        if k == g_page then fill = true else c = dim(c) end
        ring = { rgb = c, amount = 16383 }
      elseif k == SONG_KNOB and doc and g_key ~= 0 then
        local c = SONG_RING
        if song then fill = true else c = dim(c) end
        lab, ring = "Song", { rgb = c, amount = 16383 }
      elseif k == PIN_KNOB and pin_ok then
        -- Pin (1.1 f1): full and filled while pinned, dimmed otherwise
        local c = SONG_RING
        if g_pin then fill = true else c = dim(c) end
        lab, ring = "Pin", { rgb = c, amount = 16383 }
      elseif k == 16 then
        lab, ring = "EXIT", { rgb = EXIT_RING, amount = 16383 }
      end
      labels[k], fills[k] = lab, fill
      g_rings[k - 1] = ring
    end
    if song then
      title = VERSION_HEADER
    else
      title = head_line(device_name(), "PG " .. g_page .. "/" .. g_pages)
    end
  else
    for k = 1, 16 do
      local item = 16 * p0 + k
      local lab, ring = "", { amount = 0 }
      if song then
        -- dark unless engaged (v9.2): a knob's value ring in white while touched; a state push
        -- (SONG_STATE) its state only (Play green, Record red, the others white; off dark); any
        -- other push white while held and TOGETHER_MS after
        local r, b = TROT_BASE - 1 + item, TBUT_BASE - 1 + item
        if item <= 16 * SONG_PAGES and remote.is_item_enabled(r) then
          lab = cell_label("Song", r)
          if song_engaged(k, now, READOUT_MS) then
            local v = remote.get_item_value(r) or 0
            ring = { rgb = ON_RING, amount = math.floor(v * 129 + 0.5), bi = is_bi(r) }
          end
        elseif item <= 16 * SONG_PAGES and remote.is_item_enabled(b)
               and remote.get_item_name(b) ~= STOP_REMOTABLE then   -- Stop: push 1's, never shown
          lab = cell_label("Song", b)
          local st = SONG_STATE[remote.get_item_name(b) or ""]
          if remote.get_item_name(b) == PLAY_REMOTABLE and (remote.get_item_value(b) or 0) >= 0.5
             and song_item(STOP_REMOTABLE) ~= nil then
            lab = (LABELS["Song"] or {})[STOP_REMOTABLE] or STOP_REMOTABLE   -- playing: push 1 stops
          end
          if st ~= nil then
            if (remote.get_item_value(b) or 0) >= 0.5 then
              local c = ON_RING
              if st == "G" then c = PLAY_RING elseif st == "R" then c = RED_RING end
              ring = { rgb = c, amount = 16383 }
            end
          elseif song_engaged(k, now, TOGETHER_MS) then
            ring = { rgb = ON_RING, amount = 16383 }
          end
        end
      elseif item <= MAX_ROTARY and remote.is_item_enabled(rot_item(item))
             and not (k == 15 and pair_prev(item + 1) ~= nil) then   -- a pair's knob 15: empty
        local it = rot_item(item)
        lab = cell_label(g_key, it)
        if remote.get_item_name(it) == PATCH_REMOTABLE or (k == 16 and pair_prev(item) ~= nil) then
          lab = PATCH_LABEL
        end
        local v = remote.get_item_value(it) or 0
        ring = { rgb = knob_color(it, g_key), amount = math.floor(v * 129 + 0.5), bi = is_bi(it) }
      end
      local fill = (k == g_last)
      local t = g_touch[k]
      if t ~= nil then
        if now - t < TOGETHER_MS then fill = true else g_touch[k] = nil end
      end
      if not song then gs[k] = section_of(g_key, p0 + 1, k) end
      labels[k], fills[k] = lab, fill
      g_rings[k - 1] = ring
    end
    if song then
      local name = "Song"
      if g_pin then name = "Song Pin" end
      title = head_line(name, string.format("%-4s %d", page_name(g_page), g_page))
    elseif g_key == 0 and g_title == "" then
      title = VERSION_HEADER
    else
      title = head_line(device_name(), string.format("%-4s %d", page_name(g_page), g_page))
    end
    local ro = g_head_ro
    if ro ~= nil then
      if now - ro.at < READOUT_MS and remote.is_item_enabled(ro.item) then
        title = readout_text(ro)
      else
        g_head_ro = nil
      end
    end
  end
  -- draw what changed into the canvas
  title = clean(title, 15)
  if g_drawn[0] ~= title then
    draw_region(0, title, false)
    g_drawn[0] = title
  end
  -- outlines on device pages only (gs, the section letters, stays empty on the Song page and in the overlay)
  local ol = {}
  if OUTLINES then ol = outline_keys(gs) end
  for k = 1, 16 do
    local n = 4
    if labels[k] == PATCH_LABEL then n = 5 end
    local lab = trim_end(clean(labels[k], n))
    labels[k] = lab
    local key = lab .. "|0|" .. (ol[k] or "")
    if fills[k] then key = lab .. "|1" end
    if g_drawn[k] ~= key then
      draw_region(k, lab, fills[k], ol[k])
      g_drawn[k] = key
    end
  end
  g_model = { title = title, labels = labels, fills = fills, outlines = ol }
  g_dirty = false
end

-- a cell's label: LABELS[key][the remotable's name], else Reason's shortest name
function cell_label(key, it)
  local t, n = LABELS[key], remote.get_item_name(it)
  if t ~= nil and n ~= nil and t[n] ~= nil then return t[n] end
  return remote.get_item_shortest_name(it) or ""
end

-- the Song page's Transport Button mapped to remotable name, else nil
function song_item(name)
  for i = TBUT_BASE, TBUT_BASE + 16 * SONG_PAGES - 1 do
    if remote.is_item_enabled(i) and remote.get_item_name(i) == name then return i end
  end
  return nil
end

function readout_active()
  return g_head_ro ~= nil or next(g_touch) ~= nil or next(g_lit) ~= nil
end

-- the Song page: knob k (1-16) is engaged (its push held, or touched in the last span ms)
function song_engaged(k, now, span)
  if g_held[k - 1] ~= nil then return true end
  local t = g_lit[k]
  return t ~= nil and now - t < span
end

-- the focused device's SCOPES key: an enabled Scene N PC item gives N; else an
-- enabled Device item gives its mode's name (Reason gives the mode's number; a
-- name is taken as it is, as in is_bi); else, or for "None", 0 (generic)
function scope_key()
  local s = 0
  for i = SCENE_BASE, SCENE_BASE + 15 do
    if remote.is_item_enabled(i) then s = i - SCENE_BASE + 1 end
  end
  if s == 0 and remote.is_item_enabled(DEVICE_ITEM) then
    local m = DEVICE_KEY[remote.get_item_mode(DEVICE_ITEM)]
    if m ~= nil and SCOPES[m] ~= nil then s = m end
  end
  return s
end

-- a Previous / Next pair on knobs 15 / 16 of the page whose knob 16 is rotary number n:
-- Select Previous Patch's item, else nil. Knob 16 then turns both (up: next, down: previous)
-- and knob 15 shows nothing and does nothing (devices with no Select Patch Delta: Polytone;
-- and Europa until map v2.3.0, v9.1)
function pair_prev(n)
  if n > MAX_ROTARY then return nil end
  local nx, pv = rot_item(n), rot_item(n - 1)
  if remote.is_item_enabled(nx) and remote.is_item_enabled(pv)
     and remote.get_item_name(nx) == NEXT_REMOTABLE and remote.get_item_name(pv) == PREV_REMOTABLE then
    return pv
  end
  return nil
end

-- the ID line's text (Patch Name, v9.1): the enabled Scene N PC item, else the Device item
function id_text()
  local id = DEVICE_ITEM
  if g_key ~= 0 and tostring(g_key) ~= g_key then id = SCENE_BASE - 1 + g_key end   -- a number: Scene N
  if not remote.is_item_enabled(id) then return "" end
  return remote.get_item_text_value(id) or ""
end

function remote_set_state(changed_items)
  local lo, hi = 16 * (g_page - 1) + 1, 16 * g_page
  local song = on_song()
  local focus, rekey = false, false
  for _, item in ipairs(changed_items) do
    local rn = rot_number(item)
    if item >= TROT_BASE and item < ROT2_BASE then
      -- a Transport item: only the shown Song page's (Bar Position changes every bar
      -- while playing: that must never redraw a device page)
      if song and ((item >= TROT_BASE - 1 + lo and item <= TROT_BASE - 1 + hi)
                   or (item >= TBUT_BASE - 1 + lo and item <= TBUT_BASE - 1 + hi)) then
        g_dirty = true
      end
    elseif rn ~= nil and rn >= lo and rn <= hi then
      if not song then g_dirty = true end
    elseif item == TITLE_ITEM then
      local t = ""
      if remote.is_item_enabled(TITLE_ITEM) then t = remote.get_item_text_value(TITLE_ITEM) or "" end
      if t ~= g_title then g_title = t; focus = true end
      rekey = true
    elseif item == DEVICE_ITEM or (item >= SCENE_BASE and item < SCENE_BASE + 16) then
      rekey = true
    end
  end
  if rekey then
    -- a patch change moves the Device item's value but keeps its mode: the key, and the page, stay
    local s = scope_key()
    if s ~= g_key then g_key = s; focus = true end
  end
  if focus and g_pin then
    -- pinned (1.1 f1): the Song page and its page stay; the codec follows focus behind it, and
    -- unpinning goes to the new device's page 1
    g_dev_page, g_dirty = 1, true
    if not g_active then g_active, g_entered = true, false end
  elseif focus then
    -- another device: page 1, no readout or fill, and back into Remote mode if Shift + 16 left it;
    -- the Song page when no scope matches, else the device (this also ends a Shift + 15)
    g_page, g_dirty, g_urgent = 1, true, true
    g_song = (g_key == 0)
    clear_touch()
    count_pages()
    if not g_active then g_active, g_entered = true, false end
  end
  if g_dirty or readout_active() then build_state(remote.get_time_ms()) end
end

-- the rectangle in flight is done (drawn, given up, or timed out)
function fly_done()
  local f = g_fly
  g_fly = nil
  if f == nil then return end
  if f.band ~= nil then
    if f.band >= 7 then
      for r = 0, 16 do g_sent[r] = g_snap[r] end
      g_band, g_snap = nil, nil
    else
      g_band = f.band + 1
    end
  else
    g_sent[f.region] = f.key
  end
end

-- a display reply (53 ACK / 54 NACK): command, status, x, y, w, h
function display_reply(ok, p)
  local f = g_fly
  if f == nil or p[1] ~= 8 or p[3] ~= f.x or p[4] ~= f.y or p[5] ~= f.w or p[6] ~= f.h then return end
  if ok then
    fly_done()
  elseif f.tries < 2 then
    f.resend = true                      -- once
  else
    g_nacks = g_nacks + 1
    if remote.trace ~= nil then remote.trace("OXI E16: rect NACK twice, status " .. tostring(p[2])) end
    fly_done()
  end
end

function oxi_sysex(ev)
  if ev[1] ~= 240 or ev[2] ~= 0 or ev[3] ~= 33 or ev[4] ~= 91 or ev[5] ~= 2 or ev[6] ~= 1 then
    return
  end
  local n = table.getn(ev)
  local i = 7
  if ev[7] == 6 then i = 8 end
  local cmd = ev[i]
  if cmd ~= 83 and cmd ~= 84 then return end   -- the Lua console (09) and anything else: ignored
  if ev[i + 1] == 247 then
    if cmd == 83 then                       -- the enter ACK
      local now = remote.get_time_ms()
      if g_last_ack >= 0 and now - g_last_ack > LINK_LOST_MS then
        g_full, g_sent_rings, g_urgent = true, {}, true   -- the E16 came back blank: redraw
      end
      g_last_ack, g_acked = now, true
    end
    return
  end
  display_reply(cmd == 83, unpack7(ev, i + 1, n - 1))
end

-- a push without Shift: the page's bank, Button momentary + Latch toggled from Reason's value
function push(note, down, time_stamp)
  local now = remote.get_time_ms()
  if not down then
    local b = g_held[note]
    if b ~= nil then
      g_held[note] = nil
      remote.handle_input({ time_stamp = time_stamp, item = b, value = 0 })
      if on_song() then g_lit[note + 1], g_dirty = now, true end   -- lit READOUT_MS more (v9.2)
    end
    return
  end
  if on_song() then
    -- the Song page: Transport Button 16*(p-1)+n, momentary (Reason toggles a Toggle remotable)
    local b = TBUT_BASE + 16 * (g_page - 1) + note
    if remote.is_item_enabled(b) and remote.get_item_name(b) == STOP_REMOTABLE then return end
    if remote.is_item_enabled(b) and remote.get_item_name(b) == PLAY_REMOTABLE
       and (remote.get_item_value(b) or 0) >= 0.5 then
      -- Play / Stop: while playing, the push presses Stop (its press and release, as one push)
      local s = song_item(STOP_REMOTABLE)
      if s ~= nil then b = s end
    end
    if remote.is_item_enabled(b) then
      remote.handle_input({ time_stamp = time_stamp, item = b, value = 1 })
      g_held[note] = b
      g_head_ro = { item = b, kind = "button", at = now }
      g_touch[note + 1], g_last, g_dirty = now, note + 1, true
      g_lit[note + 1] = now
    end
    return
  end
  local row = SCOPES[g_key]
  local bank = 1
  if row ~= nil then bank = bank_of(row, g_page) end
  if bank == 0 then return end
  local n = 16 * (bank - 1) + note + 1
  local button, latch = but_item(n), LATCH_BASE - 1 + n
  if n > 64 then latch = nil end           -- Buttons 65-192 have no Latch twins
  local shown = nil
  if button ~= nil and remote.is_item_enabled(button) then
    remote.handle_input({ time_stamp = time_stamp, item = button, value = 1 })
    g_held[note], shown = button, button
  end
  if latch ~= nil and remote.is_item_enabled(latch) then
    local v = remote.get_item_value(latch) or 0
    local nv = 1
    if v >= 0.5 then nv = 0 end
    remote.handle_input({ time_stamp = time_stamp, item = latch, value = nv })
    shown = latch
  end
  if shown ~= nil then
    g_head_ro = { item = shown, kind = "button", at = now }
    g_touch[note + 1], g_last, g_dirty = now, note + 1, true
  end
end

function remote_process_midi(ev)
  local st = ev[1]
  if st == 240 then
    oxi_sysex(ev)
    return true        -- ACKs, the Lua console (09) and any other OXI SysEx: used here
  end
  if not g_active then return false end   -- out of Remote mode: the E16's scenes talk, ignore
  if st == 176 and ev[2] >= 1 and ev[2] <= 16 then             -- B0: a turn
    local n = 16 * (g_page - 1) + ev[2]
    local item = rot_item(n)
    if on_song() then
      item = nil
      if n <= 16 * SONG_PAGES then item = TROT_BASE - 1 + n end
    end
    if item ~= nil then
      local v, kind, send = rel(ev[3]), "rotary", true
      local on = remote.is_item_enabled(item)
      if on and remote.get_item_name(item) == PATCH_REMOTABLE then
        -- the patch knob: one patch a message, however fast the turn
        kind = "patch"
        if v > 1 then v = 1 elseif v < -1 then v = -1 end
      elseif ev[2] >= 15 and not on_song() then
        -- a Previous / Next pair: knob 16 steps one patch a message (up: Next, down: Previous,
        -- each sent +1, as a turn up of its own knob was); knob 15 is empty
        local pv = pair_prev(16 * g_page)
        if pv ~= nil then
          if ev[2] == 15 then
            send, on = false, false
          elseif v < 0 then
            item = pv
          end
          v = 1
        end
      end
      if send then remote.handle_input({ time_stamp = ev.time_stamp, item = item, value = v }) end
      if not g_shift and on then
        local now = remote.get_time_ms()
        g_head_ro = { item = item, kind = kind, at = now }
        g_touch[ev[2]], g_last, g_dirty = now, ev[2], true
        if on_song() then g_lit[ev[2]] = now end
      end
    end
    return true
  end
  if st == 144 or st == 128 then                               -- 90 / 80: pushes, Shift
    local note, down = ev[2], (st == 144 and ev[3] > 0)
    if note == SHIFT_NOTE then
      if down ~= g_shift then
        g_shift, g_dirty, g_urgent = down, true, true
        cancel_readout()                    -- the last touched knob stays filled after Shift
        if down then count_pages() end
      end
    elseif note >= 0 and note < 16 then
      if down and g_shift then
        if note < g_pages and note < MAX_PAGES then
          if g_page ~= note + 1 then
            g_page, g_dirty, g_urgent = note + 1, true, true   -- rebuilt in remote_set_state
            clear_touch()
          end
        elseif (note == SONG_KNOB - 1 and g_key ~= 0 or note == PIN_KNOB - 1) and has_doc() then
          -- Shift + 15: the Song page over this device, or back to the device's page (and unpin);
          -- Shift + 14: pin the Song page (bringing it up), or unpin and go back as Shift + 15 does
          -- (with no mapped device in focus the Song page stays)
          local back = g_song and (note == SONG_KNOB - 1 or g_pin)
          if note == PIN_KNOB - 1 then g_pin = not g_pin else g_pin = false end
          if back then
            if g_key ~= 0 then g_song, g_page = false, g_dev_page end
          elseif not g_song then
            g_song, g_dev_page, g_page = true, g_page, 1
          end
          clear_touch()
          count_pages()
          if g_page > g_pages then g_page = g_pages end
          g_dirty, g_urgent = true, true
        elseif note == 15 then
          g_active, g_exit_pending = false, true
        end
      elseif not g_shift or not down then
        push(note, down, ev.time_stamp)
      end
    end
    return true
  end
  return false
end

-- at most one rectangle: the next band, else the first changed cell, else the header once its 40 ms are up
function display_step(now, out)
  local f = g_fly
  if f ~= nil then
    if f.resend then
      f.resend, f.tries, f.at = false, f.tries + 1, now
      if f.region ~= nil then f.key = g_drawn[f.region] end
      table.insert(out, rect_msg(f.x, f.y, f.w, f.h))
      return
    end
    if now - f.at < DISPLAY_WAIT_MS then return end
    g_timeouts = g_timeouts + 1             -- no reply: take it as drawn
    fly_done()
  end
  if g_band == nil and not g_full then
    local dirty = 0
    for r = 0, 16 do
      if g_drawn[r] ~= g_sent[r] then dirty = dirty + 1 end
    end
    if dirty > BANDS_OVER then g_full = true end
    if dirty == 0 then g_urgent = false; return end
  end
  if g_full then
    g_full, g_band, g_snap, g_sent = false, 0, {}, {}
    for r = 0, 16 do g_snap[r] = g_drawn[r] end
  end
  if g_band ~= nil then
    g_fly = { x = 0, y = g_band * BAND_H, w = W, h = BAND_H, at = now, tries = 1, band = g_band }
    table.insert(out, rect_msg(0, g_band * BAND_H, W, BAND_H))
    return
  end
  for i = 1, 17 do
    local r = i
    if i == 17 then r = 0 end
    if g_drawn[r] ~= g_sent[r] and (r > 0 or g_urgent or g_region_at[r] == nil or now - g_region_at[r] >= REGION_GAP_MS) then
      local x, y, w, h = region_rect(r)
      g_fly = { x = x, y = y, w = w, h = h, at = now, tries = 1, region = r, key = g_drawn[r] }
      g_region_at[r] = now
      table.insert(out, rect_msg(x, y, w, h))
      return
    end
  end
end

function remote_deliver_midi(max_bytes, port)
  local out = {}
  local now = remote.get_time_ms()
  if g_exit_pending then
    g_exit_pending, g_entered, g_shift = false, false, false
    table.insert(out, exit_msg())
    return out
  end
  if not g_active then return out end
  if not g_entered then
    -- a fresh enter: wait for the ACK (at most ACK_WAIT_MS), draw, and draw again REDRAW_MS later
    g_sent_rings, g_acked, g_urgent = {}, false, true
    g_fly, g_band, g_snap, g_full = nil, nil, nil, true
    g_entered, g_enter_at, g_redraw_at = true, now, now + REDRAW_MS
    table.insert(out, enter_msg())
    return out
  end
  if now - g_enter_at >= KEEPALIVE_MS then
    g_enter_at = now
    table.insert(out, enter_msg())       -- keepalive: the draw below still goes out with it
  end
  if not g_acked and now - g_enter_at < ACK_WAIT_MS then return out end
  if g_redraw_at >= 0 and now >= g_redraw_at then
    g_redraw_at, g_full, g_sent_rings, g_urgent = -1, true, {}, true
  end
  local recs = {}
  for k = 0, 15 do
    local r, s = g_rings[k], g_sent_rings[k]
    if r ~= nil and (s == nil or not same_ring(r, s)) then
      table.insert(recs, { knob = k, rgb = r.rgb, amount = r.amount, bi = r.bi })
      g_sent_rings[k] = r
    end
  end
  if table.getn(recs) > 0 then table.insert(out, rings_msg(recs)) end
  display_step(now, out)                 -- after the rings, so a turn's ring isn't behind a rectangle
  return out
end

function same_ring(a, b)
  if a.amount ~= b.amount or (a.bi and true or false) ~= (b.bi and true or false) then return false end
  local x, y = a.rgb or { 0, 0, 0 }, b.rgb or { 0, 0, 0 }
  return x[1] == y[1] and x[2] == y[2] and x[3] == y[3]
end

-- ==============================================================
-- LABELS: every mapped knob's 4-character cell label
-- ==============================================================

-- @@labels begin
-- Written by tools/remote_labels.py from the map; don't edit (rerun it after a map change).
-- Scope key (Scene N's number, the Device mode name, or "Song") -> remotable name -> cell label.
LABELS = {
  [1] = {
    ["Filter Freq"] = "Freq",
    ["Filter Res"] = "Reso",
    ["Filter Kbd Track"] = "Trac",
    ["Filter Env Amount"] = "Env",
    ["Filter Env Attack"] = "FAtt",
    ["Filter Env Decay"] = "FDec",
    ["Filter Env Sustain"] = "FSus",
    ["Filter Env Release"] = "FRel",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Sustain"] = "Sust",
    ["Amp Env Release"] = "Rele",
    ["Filter2 Freq"] = "Frq2",
    ["Filter2 Res"] = "Res2",
    ["Master Level"] = "Mast",
    ["Osc1 Phase Diff"] = "Dif1",
    ["Osc1 Octave"] = "Oct1",
    ["Osc1 Semitone"] = "Sem1",
    ["Osc1 Fine Tune"] = "Tun1",
    ["Osc2 Phase Diff"] = "Dif2",
    ["Osc2 Octave"] = "Oct2",
    ["Osc2 Semitone"] = "Sem2",
    ["Osc2 Fine Tune"] = "Tun2",
    ["Osc1 Phase Mode"] = "PMd1",
    ["Osc2 Phase Mode"] = "PMd2",
    ["FM Amount"] = "FM",
    ["Osc Mix"] = "Mix",
    ["Noise Decay"] = "Deca",
    ["Noise Color"] = "Colo",
    ["Noise Level"] = "Nois",
    ["Pitch Bend Range"] = "Rang",
    ["Portamento"] = "Port",
    ["Polyphony"] = "Poly",
    ["Mod Env Gain"] = "Gain",
    ["Mod Env Dest"] = "Dest",
    ["Mod Env Attack"] = "Atta",
    ["Mod Env Decay"] = "Deca",
    ["Mod Env Sustain"] = "Sust",
    ["Mod Env Release"] = "Rele",
    ["LFO1 Rate"] = "Rat1",
    ["LFO1 Amount"] = "Amt1",
    ["LFO2 Rate"] = "Rat2",
    ["LFO2 Amount"] = "Amt2",
    ["LFO2 Dest"] = "Dst2",
    ["LFO2 Kbd Track"] = "Trk2",
    ["LFO2 Delay"] = "Del2",
    ["Amp Vel Amount"] = "VAmp",
    ["FM Vel Amount"] = "VFM",
    ["Mod Env Vel Amount"] = "VMod",
    ["Phase Vel Amount"] = "VPhs",
    ["Filter2 Freq Vel Amount"] = "VFr2",
    ["Filter Env Vel Amount"] = "VEnv",
    ["Filter Decay Vel Amount"] = "VDec",
    ["Mix Vel Amount"] = "VMix",
    ["Amp Attack Vel Amount"] = "VAtt",
    ["Filter Freq Mod Wheel Amount"] = "WFrq",
    ["Filter Res Mod Wheel Amount"] = "WRes",
    ["LFO1 Mod Wheel Amount"] = "WLFO",
    ["Phase Diff Mod Wheel Amount"] = "WPhs",
    ["FM Mod Wheel Amount"] = "WFM",
    ["Filter Freq Ext Mod"] = "XFrq",
    ["LFO1 Ext Mod"] = "XLFO",
  },
  [2] = {
    ["Portamento"] = "Port",
    ["Rotary 1"] = "Rot1",
    ["Rotary 2"] = "Rot2",
    ["Master Level"] = "Mast",
    ["Filter 1 Drive"] = "Driv",
    ["Filter 1 Freq"] = "Fre1",
    ["Filter 1 Res"] = "Res1",
    ["Filter 1 Env Amount"] = "Env",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Sustain"] = "Sust",
    ["Amp Env Release"] = "Rele",
    ["Filter 2 Freq"] = "Fre2",
    ["Filter 2 Res"] = "Res2",
    ["Osc 1 Mod"] = "Mod1",
    ["Osc 1 And 2 Balance"] = "Bal",
    ["Osc 2 Mod"] = "Mod2",
    ["Osc 1 And 2 Level"] = "Lv12",
    ["Osc 3 Mod"] = "Mod3",
    ["Osc 3 Level"] = "Lvl3",
    ["Shaper Drive"] = "Driv",
    ["Amplifier Gain"] = "Gain",
    ["LFO 1 Rate"] = "Rat1",
    ["LFO 1 Delay"] = "Del1",
    ["Delay Time"] = "Time",
    ["Delay Feedback"] = "Fdbk",
    ["Mod Env Delay"] = "MDel",
    ["Mod Env Attack"] = "Atta",
    ["Mod Env Decay"] = "Deca",
    ["Mod Env Release"] = "MRel",
    ["Filter Env Attack"] = "FAtt",
    ["Filter Env Decay"] = "FDec",
    ["Filter Env Sustain"] = "FSus",
    ["Filter Env Release"] = "FRel",
    ["Filter 3 Freq"] = "Fre3",
    ["Filter 3 Res"] = "Res3",
    ["LFO 2 Rate"] = "Rat2",
    ["LFO 2 Delay"] = "Del2",
    ["Step Sequencer Run Mode"] = "Mode",
    ["Step Sequencer Direction"] = "Dire",
    ["Step Sequencer Synced"] = "Sync",
    ["Step Sequencer Rate"] = "Rate",
    ["Step Sequencer Octave Range"] = "Rang",
    ["Pattern Reset All"] = "All",
    ["Step Sequencer Step Count"] = "Coun",
    ["Pattern Step Note 1"] = "Not1",
    ["Pattern Step Note 2"] = "Not2",
    ["Pattern Step Note 3"] = "Not3",
    ["Pattern Step Note 4"] = "Not4",
    ["Pattern Step Note 5"] = "Not5",
    ["Pattern Step Note 6"] = "Not6",
    ["Pattern Step Note 7"] = "Not7",
    ["Pattern Step Note 8"] = "Not8",
    ["Pattern Step Note 9"] = "Not9",
    ["Pattern Step Note 10"] = "No10",
    ["Pattern Step Note 11"] = "No11",
    ["Pattern Step Note 12"] = "No12",
    ["Pattern Step Note 13"] = "No13",
    ["Pattern Step Note 14"] = "No14",
    ["Pattern Step Note 15"] = "No15",
    ["Pattern Step Note 16"] = "No16",
    ["Pattern Step Vel 1"] = "Vel1",
    ["Pattern Step Vel 2"] = "Vel2",
    ["Pattern Step Vel 3"] = "Vel3",
    ["Pattern Step Vel 4"] = "Vel4",
    ["Pattern Step Vel 5"] = "Vel5",
    ["Pattern Step Vel 6"] = "Vel6",
    ["Pattern Step Vel 7"] = "Vel7",
    ["Pattern Step Vel 8"] = "Vel8",
    ["Pattern Step Vel 9"] = "Vel9",
    ["Pattern Step Vel 10"] = "Ve10",
    ["Pattern Step Vel 11"] = "Ve11",
    ["Pattern Step Vel 12"] = "Ve12",
    ["Pattern Step Vel 13"] = "Ve13",
    ["Pattern Step Vel 14"] = "Ve14",
    ["Pattern Step Vel 15"] = "Ve15",
    ["Pattern Step Vel 16"] = "Ve16",
    ["Pattern Step Gate Length 1"] = "Len1",
    ["Pattern Step Gate Length 2"] = "Len2",
    ["Pattern Step Gate Length 3"] = "Len3",
    ["Pattern Step Gate Length 4"] = "Len4",
    ["Pattern Step Gate Length 5"] = "Len5",
    ["Pattern Step Gate Length 6"] = "Len6",
    ["Pattern Step Gate Length 7"] = "Len7",
    ["Pattern Step Gate Length 8"] = "Len8",
    ["Pattern Step Gate Length 9"] = "Len9",
    ["Pattern Step Gate Length 10"] = "Le10",
    ["Pattern Step Gate Length 11"] = "Le11",
    ["Pattern Step Gate Length 12"] = "Le12",
    ["Pattern Step Gate Length 13"] = "Le13",
    ["Pattern Step Gate Length 14"] = "Le14",
    ["Pattern Step Gate Length 15"] = "Le15",
    ["Pattern Step Gate Length 16"] = "Le16",
    ["Pattern Step Curve 1 1"] = "Cur1",
    ["Pattern Step Curve 1 2"] = "Cur2",
    ["Pattern Step Curve 1 3"] = "Cur3",
    ["Pattern Step Curve 1 4"] = "Cur4",
    ["Pattern Step Curve 1 5"] = "Cur5",
    ["Pattern Step Curve 1 6"] = "Cur6",
    ["Pattern Step Curve 1 7"] = "Cur7",
    ["Pattern Step Curve 1 8"] = "Cur8",
    ["Pattern Step Curve 1 9"] = "Cur9",
    ["Pattern Step Curve 1 10"] = "Cu10",
    ["Pattern Step Curve 1 11"] = "Cu11",
    ["Pattern Step Curve 1 12"] = "Cu12",
    ["Pattern Step Curve 1 13"] = "Cu13",
    ["Pattern Step Curve 1 14"] = "Cu14",
    ["Pattern Step Curve 1 15"] = "Cu15",
    ["Pattern Step Curve 1 16"] = "Cu16",
    ["Pattern Step Curve 2 1"] = "Cur1",
    ["Pattern Step Curve 2 2"] = "Cur2",
    ["Pattern Step Curve 2 3"] = "Cur3",
    ["Pattern Step Curve 2 4"] = "Cur4",
    ["Pattern Step Curve 2 5"] = "Cur5",
    ["Pattern Step Curve 2 6"] = "Cur6",
    ["Pattern Step Curve 2 7"] = "Cur7",
    ["Pattern Step Curve 2 8"] = "Cur8",
    ["Pattern Step Curve 2 9"] = "Cur9",
    ["Pattern Step Curve 2 10"] = "Cu10",
    ["Pattern Step Curve 2 11"] = "Cu11",
    ["Pattern Step Curve 2 12"] = "Cu12",
    ["Pattern Step Curve 2 13"] = "Cu13",
    ["Pattern Step Curve 2 14"] = "Cu14",
    ["Pattern Step Curve 2 15"] = "Cu15",
    ["Pattern Step Curve 2 16"] = "Cu16",
  },
  [3] = {
    ["Filter Type"] = "Type",
    ["Filter Drive"] = "Driv",
    ["Filter Reso"] = "Reso",
    ["Filter Freq"] = "Freq",
    ["Filter Kbd"] = "Kbd",
    ["Filter Mod"] = "Mod",
    ["Filter Vel"] = "FVel",
    ["Master Volume"] = "Vol",
    ["Amp Attack"] = "Atta",
    ["Amp Decay"] = "Deca",
    ["Amp Sustain"] = "Sust",
    ["Amp Release"] = "Rele",
    ["Pan"] = "Pan",
    ["Amp Gain"] = "Gain",
    ["Amp Velocity"] = "AVel",
    ["Osc1 Oct"] = "Oct",
    ["Osc1 Semi"] = "Semi",
    ["Osc1 Tune"] = "Tune",
    ["Osc1 Wave"] = "Wave",
    ["Osc1 Shape"] = "Shap",
    ["Osc1 Shape Amt"] = "ShAm",
    ["Osc1 Mod1 Amt"] = "Mod1",
    ["Osc1 Mod2 Amt"] = "Mod2",
    ["Osc1 Filter Freq"] = "Freq",
    ["Osc1 Filter Reso"] = "Reso",
    ["Osc1 Harm Pos"] = "HPos",
    ["Osc1 Harm Amt"] = "HAmt",
    ["Osc1 Count"] = "Unis",
    ["Osc1 Blend"] = "Blnd",
    ["Osc1 Detune"] = "Detn",
    ["Osc1 Spread"] = "Sprd",
    ["Osc2 Oct"] = "Oct",
    ["Osc2 Semi"] = "Semi",
    ["Osc2 Tune"] = "Tune",
    ["Osc2 Wave"] = "Wave",
    ["Osc2 Shape"] = "Shap",
    ["Osc2 Shape Amt"] = "ShAm",
    ["Osc2 Mod1 Amt"] = "Mod1",
    ["Osc2 Mod2 Amt"] = "Mod2",
    ["Osc2 Filter Freq"] = "Freq",
    ["Osc2 Filter Reso"] = "Reso",
    ["Osc2 Harm Pos"] = "HPos",
    ["Osc2 Harm Amt"] = "HAmt",
    ["Osc2 Count"] = "Unis",
    ["Osc2 Blend"] = "Blnd",
    ["Osc2 Detune"] = "Detn",
    ["Osc2 Spread"] = "Sprd",
    ["Osc3 Oct"] = "Oct",
    ["Osc3 Semi"] = "Semi",
    ["Osc3 Tune"] = "Tune",
    ["Osc3 Wave"] = "Wave",
    ["Osc3 Shape"] = "Shap",
    ["Osc3 Shape Amt"] = "ShAm",
    ["Osc3 Mod1 Amt"] = "Mod1",
    ["Osc3 Mod2 Amt"] = "Mod2",
    ["Osc3 Filter Freq"] = "Freq",
    ["Osc3 Filter Reso"] = "Reso",
    ["Osc3 Harm Pos"] = "HPos",
    ["Osc3 Harm Amt"] = "HAmt",
    ["Osc3 Count"] = "Unis",
    ["Osc3 Blend"] = "Blnd",
    ["Osc3 Detune"] = "Detn",
    ["Osc3 Spread"] = "Sprd",
    ["Osc1 Level"] = "Lvl1",
    ["Osc1 Pan"] = "Pan1",
    ["Key Mode"] = "KMod",
    ["Portamento Mode"] = "PMod",
    ["Osc2 Level"] = "Lvl2",
    ["Osc2 Pan"] = "Pan2",
    ["Portamento"] = "Port",
    ["Pitch Bend Range"] = "Rang",
    ["Osc3 Level"] = "Lvl3",
    ["Osc3 Pan"] = "Pan3",
    ["Voices"] = "Voic",
    ["Env 1 Rate"] = "E1Ra",
    ["Env 2 Rate"] = "E2Ra",
    ["Env 3 Rate"] = "E3Ra",
    ["Env 4 Rate"] = "E4Ra",
    ["LFO 1 Wave"] = "Wav1",
    ["LFO 1 Rate"] = "Rat1",
    ["LFO 1 Delay"] = "Del1",
    ["LFO 1 SyncRate"] = "Syn1",
    ["LFO 2 Wave"] = "Wav2",
    ["LFO 2 Rate"] = "Rat2",
    ["LFO 2 Delay"] = "Del2",
    ["LFO 2 SyncRate"] = "Syn2",
    ["LFO 3 Wave"] = "Wav3",
    ["LFO 3 Rate"] = "Rat3",
    ["LFO 3 Delay"] = "Del3",
    ["LFO 3 SyncRate"] = "Syn3",
    ["Mod1 Dest1 Amt"] = "M1D1",
    ["Mod1 Dest2 Amt"] = "M1D2",
    ["Mod5 Dest1 Amt"] = "M5D1",
    ["Mod5 Dest2 Amt"] = "M5D2",
    ["Mod2 Dest1 Amt"] = "M2D1",
    ["Mod2 Dest2 Amt"] = "M2D2",
    ["Mod6 Dest1 Amt"] = "M6D1",
    ["Mod6 Dest2 Amt"] = "M6D2",
    ["Mod3 Dest1 Amt"] = "M3D1",
    ["Mod3 Dest2 Amt"] = "M3D2",
    ["Mod7 Dest1 Amt"] = "M7D1",
    ["Mod7 Dest2 Amt"] = "M7D2",
    ["Mod4 Dest1 Amt"] = "M4D1",
    ["Mod4 Dest2 Amt"] = "M4D2",
    ["Mod8 Dest1 Amt"] = "M8D1",
    ["Mod8 Dest2 Amt"] = "M8D2",
    ["Dist Type"] = "DTyp",
    ["Dist Drive"] = "Driv",
    ["Dist Tone"] = "Tone",
    ["Dist Amount"] = "Dist",
    ["Delay Time"] = "TTim",
    ["Delay Synced Time"] = "STim",
    ["Delay FB"] = "FB",
    ["Delay Amount"] = "Dela",
    ["Reverb Decay"] = "Deca",
    ["Reverb Size"] = "Size",
    ["Reverb Amount"] = "Reve",
    ["Mod Effect Type"] = "MTyp",
    ["Mod Effect Depth"] = "Dept",
    ["Mod Effect Rate"] = "Rate",
    ["Mod Effect Spread"] = "Sprd",
    ["Mod Effect Amount"] = "MAmt",
  },
  [4] = {
    ["Drum 13 Level"] = "Dr13",
    ["Drum 14 Level"] = "Dr14",
    ["Drum 15 Level"] = "Dr15",
    ["Drum 16 Level"] = "Dr16",
    ["Drum 9 Level"] = "Dru9",
    ["Drum 10 Level"] = "Dr10",
    ["Drum 11 Level"] = "Dr11",
    ["Drum 12 Level"] = "Dr12",
    ["Drum 5 Level"] = "Dru5",
    ["Drum 6 Level"] = "Dru6",
    ["Drum 7 Level"] = "Dru7",
    ["Drum 8 Level"] = "Dru8",
    ["Drum 1 Level"] = "Dru1",
    ["Drum 2 Level"] = "Dru2",
    ["Drum 3 Level"] = "Dru3",
    ["Drum 4 Level"] = "Dru4",
    ["Drum 13 Decay Offset"] = "Dc13",
    ["Drum 14 Decay Offset"] = "Dc14",
    ["Drum 15 Decay Offset"] = "Dc15",
    ["Drum 16 Decay Offset"] = "Dc16",
    ["Drum 9 Decay Offset"] = "Dcy9",
    ["Drum 10 Decay Offset"] = "Dc10",
    ["Drum 11 Decay Offset"] = "Dc11",
    ["Drum 12 Decay Offset"] = "Dc12",
    ["Drum 5 Decay Offset"] = "Dcy5",
    ["Drum 6 Decay Offset"] = "Dcy6",
    ["Drum 7 Decay Offset"] = "Dcy7",
    ["Drum 8 Decay Offset"] = "Dcy8",
    ["Drum 1 Decay Offset"] = "Dcy1",
    ["Drum 2 Decay Offset"] = "Dcy2",
    ["Drum 3 Decay Offset"] = "Dcy3",
    ["Drum 4 Decay Offset"] = "Dcy4",
    ["Drum 13 DM Decay"] = "De13",
    ["Drum 14 DM Decay"] = "De14",
    ["Drum 15 DM Decay"] = "De15",
    ["Drum 16 DM Decay"] = "De16",
    ["Drum 9 DM Decay"] = "Dec9",
    ["Drum 10 DM Decay"] = "De10",
    ["Drum 11 DM Decay"] = "De11",
    ["Drum 12 DM Decay"] = "De12",
    ["Drum 5 DM Decay"] = "Dec5",
    ["Drum 6 DM Decay"] = "Dec6",
    ["Drum 7 DM Decay"] = "Dec7",
    ["Drum 8 DM Decay"] = "Dec8",
    ["Drum 1 DM Decay"] = "Dec1",
    ["Drum 2 DM Decay"] = "Dec2",
    ["Drum 3 DM Decay"] = "Dec3",
    ["Drum 4 DM Decay"] = "Dec4",
    ["Drum 13 Tone"] = "To13",
    ["Drum 14 Tone"] = "To14",
    ["Drum 15 Tone"] = "To15",
    ["Drum 16 Tone"] = "To16",
    ["Drum 9 Tone"] = "Ton9",
    ["Drum 10 Tone"] = "To10",
    ["Drum 11 Tone"] = "To11",
    ["Drum 12 Tone"] = "To12",
    ["Drum 5 Tone"] = "Ton5",
    ["Drum 6 Tone"] = "Ton6",
    ["Drum 7 Tone"] = "Ton7",
    ["Drum 8 Tone"] = "Ton8",
    ["Drum 1 Tone"] = "Ton1",
    ["Drum 2 Tone"] = "Ton2",
    ["Drum 3 Tone"] = "Ton3",
    ["Drum 4 Tone"] = "Ton4",
    ["Drum 13 DM Pitch"] = "Pi13",
    ["Drum 14 DM Pitch"] = "Pi14",
    ["Drum 15 DM Pitch"] = "Pi15",
    ["Drum 16 DM Pitch"] = "Pi16",
    ["Drum 9 DM Pitch"] = "Pit9",
    ["Drum 10 DM Pitch"] = "Pi10",
    ["Drum 11 DM Pitch"] = "Pi11",
    ["Drum 12 DM Pitch"] = "Pi12",
    ["Drum 5 DM Pitch"] = "Pit5",
    ["Drum 6 DM Pitch"] = "Pit6",
    ["Drum 7 DM Pitch"] = "Pit7",
    ["Drum 8 DM Pitch"] = "Pit8",
    ["Drum 1 DM Pitch"] = "Pit1",
    ["Drum 2 DM Pitch"] = "Pit2",
    ["Drum 3 DM Pitch"] = "Pit3",
    ["Drum 4 DM Pitch"] = "Pit4",
    ["Drum 13 Aux 1 Send"] = "Se13",
    ["Drum 14 Aux 1 Send"] = "Se14",
    ["Drum 15 Aux 1 Send"] = "Se15",
    ["Drum 16 Aux 1 Send"] = "Se16",
    ["Drum 9 Aux 1 Send"] = "Sen9",
    ["Drum 10 Aux 1 Send"] = "Se10",
    ["Drum 11 Aux 1 Send"] = "Se11",
    ["Drum 12 Aux 1 Send"] = "Se12",
    ["Drum 5 Aux 1 Send"] = "Sen5",
    ["Drum 6 Aux 1 Send"] = "Sen6",
    ["Drum 7 Aux 1 Send"] = "Sen7",
    ["Drum 8 Aux 1 Send"] = "Sen8",
    ["Drum 1 Aux 1 Send"] = "Sen1",
    ["Drum 2 Aux 1 Send"] = "Sen2",
    ["Drum 3 Aux 1 Send"] = "Sen3",
    ["Drum 4 Aux 1 Send"] = "Sen4",
    ["Drum 13 Aux 2 Send"] = "Se13",
    ["Drum 14 Aux 2 Send"] = "Se14",
    ["Drum 15 Aux 2 Send"] = "Se15",
    ["Drum 16 Aux 2 Send"] = "Se16",
    ["Drum 9 Aux 2 Send"] = "Sen9",
    ["Drum 10 Aux 2 Send"] = "Se10",
    ["Drum 11 Aux 2 Send"] = "Se11",
    ["Drum 12 Aux 2 Send"] = "Se12",
    ["Drum 5 Aux 2 Send"] = "Sen5",
    ["Drum 6 Aux 2 Send"] = "Sen6",
    ["Drum 7 Aux 2 Send"] = "Sen7",
    ["Drum 8 Aux 2 Send"] = "Sen8",
    ["Drum 1 Aux 2 Send"] = "Sen1",
    ["Drum 2 Aux 2 Send"] = "Sen2",
    ["Drum 3 Aux 2 Send"] = "Sen3",
    ["Drum 4 Aux 2 Send"] = "Sen4",
    ["Drum 13 Bus FX Send"] = "Se13",
    ["Drum 14 Bus FX Send"] = "Se14",
    ["Drum 15 Bus FX Send"] = "Se15",
    ["Drum 16 Bus FX Send"] = "Se16",
    ["Drum 9 Bus FX Send"] = "Sen9",
    ["Drum 10 Bus FX Send"] = "Se10",
    ["Drum 11 Bus FX Send"] = "Se11",
    ["Drum 12 Bus FX Send"] = "Se12",
    ["Drum 5 Bus FX Send"] = "Sen5",
    ["Drum 6 Bus FX Send"] = "Sen6",
    ["Drum 7 Bus FX Send"] = "Sen7",
    ["Drum 8 Bus FX Send"] = "Sen8",
    ["Drum 1 Bus FX Send"] = "Sen1",
    ["Drum 2 Bus FX Send"] = "Sen2",
    ["Drum 3 Bus FX Send"] = "Sen3",
    ["Drum 4 Bus FX Send"] = "Sen4",
  },
  [5] = {
    ["Filter Env Attack"] = "Atta",
    ["Filter Env Decay"] = "Deca",
    ["Filter Env Sustain"] = "Sust",
    ["Filter Env Release"] = "Rele",
    ["Filter A Mode"] = "AMod",
    ["Filter A Resonance"] = "ARes",
    ["Filter A Freq"] = "AFrq",
    ["Filter Env Amount"] = "Env",
    ["Filter B Mode"] = "BMod",
    ["Filter B Resonance"] = "BRes",
    ["Filter B Freq"] = "BFrq",
    ["Spread Amount"] = "Sprd",
    ["Shaper Mode"] = "SMod",
    ["Shaper Amount"] = "SAmt",
    ["Master Level"] = "Mast",
    ["Oscillator A Motion"] = "Moti",
    ["Oscillator A Index"] = "Inde",
    ["Oscillator A Gain"] = "Gain",
    ["Oscillator A Shift"] = "Shif",
    ["Oscillator A Octave"] = "Octa",
    ["Oscillator A Semi"] = "Semi",
    ["Oscillator A Cent"] = "Cent",
    ["Oscillator A Attack"] = "Atta",
    ["Oscillator A Decay"] = "Deca",
    ["Oscillator A Sustain"] = "Sust",
    ["Oscillator A Release"] = "Rele",
    ["Oscillator B Motion"] = "Moti",
    ["Oscillator B Index"] = "Inde",
    ["Oscillator B Gain"] = "Gain",
    ["Oscillator B Shift"] = "Shif",
    ["Oscillator B Octave"] = "Octa",
    ["Oscillator B Semi"] = "Semi",
    ["Oscillator B Cent"] = "Cent",
    ["Oscillator B Attack"] = "Atta",
    ["Oscillator B Decay"] = "Deca",
    ["Oscillator B Sustain"] = "Sust",
    ["Oscillator B Release"] = "Rele",
    ["Modulator A Curve"] = "ACrv",
    ["Modulator A Target"] = "ATgt",
    ["Modulator A Rate"] = "ARat",
    ["Modulator A To Pitch"] = "APit",
    ["Modulator A To Index"] = "AInd",
    ["Modulator A To Shift"] = "AShf",
    ["Modulator B Curve"] = "BCrv",
    ["Modulator B To Modulator A"] = "BToA",
    ["Modulator B Target"] = "BTgt",
    ["Modulator B Rate"] = "BRat",
    ["Modulator B To Motion"] = "BMot",
    ["Modulator B To Level"] = "BLvl",
    ["Modulator B To Filter"] = "BFlt",
    ["Polyphony"] = "Poly",
    ["Velocity To Level A"] = "VLvA",
    ["Velocity To Level B"] = "VLvB",
    ["Velocity To Filter Env"] = "VEnv",
    ["Portamento"] = "Port",
    ["Velocity To Attack"] = "VAtt",
    ["Velocity To Shift"] = "VShf",
    ["Velocity To Modulator"] = "VMod",
    ["Mod Wheel To Index"] = "WInd",
    ["Mod Wheel To Shift"] = "WShf",
    ["Mod Wheel To Filter"] = "WFlt",
    ["Mod Wheel To Modulator"] = "WMod",
  },
  [6] = {
    ["Filter Drive"] = "Driv",
    ["Filter Freq"] = "Freq",
    ["Filter Reso"] = "Reso",
    ["Volume"] = "Vol",
    ["Filter Env Amount"] = "Env",
    ["Filter Key Amt"] = "Key",
    ["Filter LFO Amt"] = "LFO",
    ["Amp Velocity"] = "Vel",
    ["Amp Attack"] = "Atta",
    ["Amp Decay"] = "Deca",
    ["Amp Sustain"] = "Sust",
    ["Amp Release"] = "Rele",
    ["LFO Rate"] = "Rate",
    ["LFO Wave"] = "Wave",
    ["Osc1 Wave"] = "Wav1",
    ["Osc Mix"] = "Mix",
    ["Osc2 Wave"] = "Wav2",
    ["Portamento"] = "Port",
    ["Osc1 Oct"] = "Oct1",
    ["Osc2 Oct"] = "Oct2",
    ["Portamento Mode"] = "Mode",
    ["Noise"] = "Nois",
    ["Osc Detune"] = "Detu",
    ["Bend Range"] = "Rang",
    ["Pitch LFO Amt"] = "PLFO",
    ["FM Env Amt"] = "FMEn",
    ["Osc2 Pitch"] = "Sem2",
    ["Filter Attack"] = "Atta",
    ["Filter Decay"] = "Deca",
    ["Filter Sustain"] = "Sust",
    ["Filter Release"] = "Rele",
    ["Filter Vel"] = "Vel",
    ["Chorus Amount"] = "Chor",
    ["Delay Amount"] = "Dela",
    ["Wheel Filter Amt"] = "WFlt",
    ["Wheel LFO Amt"] = "WLFO",
    ["Chorus Rate"] = "Rate",
    ["Delay Time"] = "Time",
    ["Chorus Spread"] = "Sprd",
    ["Delay Feedback"] = "Fdbk",
  },
  [7] = {
    ["Octave"] = "Octa",
    ["Engine"] = "Engi",
    ["Semi"] = "Semi",
    ["Engine A"] = "A",
    ["Engine B"] = "B",
    ["Engine C"] = "C",
    ["Cent"] = "Cent",
    ["Mix"] = "Mix",
    ["Velocity Amp"] = "VAmp",
    ["Velocity Gen B"] = "VelB",
    ["Velocity Gen C"] = "VelC",
    ["Filter"] = "Filt",
    ["Env Engine Gen A"] = "EnvA",
    ["Mod Wheel"] = "Whee",
    ["Attack/Transient"] = "Tran",
    ["Release"] = "Rele",
    ["Env Engine Gen B"] = "EnvB",
    ["Mod Wheel Gen A"] = "WhlA",
    ["Env Engine Gen C"] = "EnvC",
    ["Spread"] = "Sprd",
    ["Volume"] = "Vol",
  },
  [8] = {
    ["Filter Freq"] = "Freq",
    ["Filter Res"] = "Reso",
    ["Filter Mode"] = "Mode",
    ["Filter Env Amount"] = "Env",
    ["Filter Env Attack"] = "FAtt",
    ["Filter Env Decay"] = "FDec",
    ["Filter Env Sustain"] = "FSus",
    ["Filter Env Release"] = "FRel",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Sustain"] = "Sust",
    ["Amp Env Release"] = "Rele",
    ["Loop Transpose"] = "Trns",
    ["Loop Level"] = "Loop",
    ["Master Level"] = "Mast",
    ["Osc Env Amount"] = "Env",
    ["Osc Octave"] = "Octa",
    ["Osc Fine Tune"] = "Tune",
    ["Transpose"] = "Trns",
    ["Filter Freq Mod Wheel Amount"] = "WFrq",
    ["Filter Res Mod Wheel Amount"] = "WRes",
    ["Filter Decay Mod Wheel Amount"] = "WDec",
    ["Polyphony"] = "Poly",
    ["Filter Env Vel Amount"] = "VEnv",
    ["Filter Decay Vel Amount"] = "VDec",
    ["Amp Vel Amount"] = "VAmp",
    ["Pitch Bend Range"] = "Rang",
    ["LFO1 Rate"] = "Rate",
    ["LFO1 Amount"] = "Amt",
    ["LFO1 Wave"] = "Wave",
    ["LFO1 Dest"] = "Dest",
    ["Notes to Slot"] = "NSlo",
    ["Selected Loop Slot"] = "SSlo",
    ["Selected Loop in Editor"] = "Edit",
    ["Trigger Next Setting"] = "Sett",
  },
  [9] = {
    ["Filter Freq"] = "Freq",
    ["Filter Res"] = "Reso",
    ["Master Volume"] = "Vol",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Release"] = "Rele",
    ["Mod Env Decay"] = "MDec",
    ["Mod Wheel"] = "Whee",
    ["External Controller"] = "Cont",
    ["External Controller Source"] = "Sour",
  },
  [10] = {
    ["Pitch Octave"] = "Octa",
    ["Pitch Semitone"] = "Semi",
    ["Pitch Cent"] = "Cent",
    ["Mode"] = "Mode",
    ["Polyphony"] = "Poly",
    ["Attack"] = "Atta",
    ["Decay"] = "Deca",
    ["Volume"] = "Vol",
    ["Harmonics"] = "Harm",
    ["Spread"] = "Sprd",
    ["Morph"] = "Morp",
    ["Fold"] = "Fold",
    ["Mod Wheel"] = "Whee",
  },
  [11] = {
    ["Ch 1 Wave"] = "Wave",
    ["Ch 1 Pitch Coarse"] = "Coar",
    ["Ch 1 Pitch Fine"] = "Fine",
    ["Ch 1 Pitch Drop"] = "Drop",
    ["Ch 1 Envelope Attack"] = "Atta",
    ["Ch 1 Envelope Decay"] = "Deca",
    ["Ch 1 Filter Type"] = "Type",
    ["Ch 1 Filter Frequency"] = "Freq",
    ["Ch 1 Filter Resonance"] = "Reso",
    ["Ch 1 Distortion Drive"] = "Driv",
    ["Ch 1 Distortion Foldback"] = "Fold",
    ["Ch 1 Distortion Bit Crush"] = "Crus",
    ["Ch 1 Reverb Size"] = "Size",
    ["Ch 1 Reverb Decay"] = "RDec",
    ["Ch 1 Delay Volume"] = "DVol",
    ["Ch 1 Delay Time"] = "Time",
    ["Ch 1 Delay Feedback"] = "Fdbk",
    ["Ch 1 LFO Wave"] = "Wave",
    ["Ch 1 LFO Rate"] = "Rate",
    ["Ch 1 LFO Destination"] = "Dest",
    ["Ch 1 LFO Scale"] = "Scal",
    ["Ch 1 Aux Mix"] = "Aux",
    ["Ch 1 Volume"] = "Vol",
    ["Ch 1 Pan"] = "Pan",
    ["Ch 2 Wave"] = "Wave",
    ["Ch 2 Pitch Coarse"] = "Coar",
    ["Ch 2 Pitch Fine"] = "Fine",
    ["Ch 2 Pitch Drop"] = "Drop",
    ["Ch 2 Envelope Attack"] = "Atta",
    ["Ch 2 Envelope Decay"] = "Deca",
    ["Ch 2 Filter Type"] = "Type",
    ["Ch 2 Filter Frequency"] = "Freq",
    ["Ch 2 Filter Resonance"] = "Reso",
    ["Ch 2 Distortion Drive"] = "Driv",
    ["Ch 2 Distortion Foldback"] = "Fold",
    ["Ch 2 Distortion Bit Crush"] = "Crus",
    ["Ch 2 Reverb Size"] = "Size",
    ["Ch 2 Reverb Decay"] = "RDec",
    ["Ch 2 Delay Volume"] = "DVol",
    ["Ch 2 Delay Time"] = "Time",
    ["Ch 2 Delay Feedback"] = "Fdbk",
    ["Ch 2 LFO Wave"] = "Wave",
    ["Ch 2 LFO Rate"] = "Rate",
    ["Ch 2 LFO Destination"] = "Dest",
    ["Ch 2 LFO Scale"] = "Scal",
    ["Ch 2 Aux Mix"] = "Aux",
    ["Ch 2 Volume"] = "Vol",
    ["Ch 2 Pan"] = "Pan",
    ["Ch 3 Wave"] = "Wave",
    ["Ch 3 Pitch Coarse"] = "Coar",
    ["Ch 3 Pitch Fine"] = "Fine",
    ["Ch 3 Pitch Drop"] = "Drop",
    ["Ch 3 Envelope Attack"] = "Atta",
    ["Ch 3 Envelope Decay"] = "Deca",
    ["Ch 3 Filter Type"] = "Type",
    ["Ch 3 Filter Frequency"] = "Freq",
    ["Ch 3 Filter Resonance"] = "Reso",
    ["Ch 3 Distortion Drive"] = "Driv",
    ["Ch 3 Distortion Foldback"] = "Fold",
    ["Ch 3 Distortion Bit Crush"] = "Crus",
    ["Ch 3 Reverb Size"] = "Size",
    ["Ch 3 Reverb Decay"] = "RDec",
    ["Ch 3 Delay Volume"] = "DVol",
    ["Ch 3 Delay Time"] = "Time",
    ["Ch 3 Delay Feedback"] = "Fdbk",
    ["Ch 3 LFO Wave"] = "Wave",
    ["Ch 3 LFO Rate"] = "Rate",
    ["Ch 3 LFO Destination"] = "Dest",
    ["Ch 3 LFO Scale"] = "Scal",
    ["Ch 3 Aux Mix"] = "Aux",
    ["Ch 3 Volume"] = "Vol",
    ["Ch 3 Pan"] = "Pan",
    ["Ch 4 Wave"] = "Wave",
    ["Ch 4 Pitch Coarse"] = "Coar",
    ["Ch 4 Pitch Fine"] = "Fine",
    ["Ch 4 Pitch Drop"] = "Drop",
    ["Ch 4 Envelope Attack"] = "Atta",
    ["Ch 4 Envelope Decay"] = "Deca",
    ["Ch 4 Filter Type"] = "Type",
    ["Ch 4 Filter Frequency"] = "Freq",
    ["Ch 4 Filter Resonance"] = "Reso",
    ["Ch 4 Distortion Drive"] = "Driv",
    ["Ch 4 Distortion Foldback"] = "Fold",
    ["Ch 4 Distortion Bit Crush"] = "Crus",
    ["Ch 4 Reverb Size"] = "Size",
    ["Ch 4 Reverb Decay"] = "RDec",
    ["Ch 4 Delay Volume"] = "DVol",
    ["Ch 4 Delay Time"] = "Time",
    ["Ch 4 Delay Feedback"] = "Fdbk",
    ["Ch 4 LFO Wave"] = "Wave",
    ["Ch 4 LFO Rate"] = "Rate",
    ["Ch 4 LFO Destination"] = "Dest",
    ["Ch 4 LFO Scale"] = "Scal",
    ["Ch 4 Aux Mix"] = "Aux",
    ["Ch 4 Volume"] = "Vol",
    ["Ch 4 Pan"] = "Pan",
    ["Ch 5 Wave"] = "Wave",
    ["Ch 5 Pitch Coarse"] = "Coar",
    ["Ch 5 Pitch Fine"] = "Fine",
    ["Ch 5 Pitch Drop"] = "Drop",
    ["Ch 5 Envelope Attack"] = "Atta",
    ["Ch 5 Envelope Decay"] = "Deca",
    ["Ch 5 Filter Type"] = "Type",
    ["Ch 5 Filter Frequency"] = "Freq",
    ["Ch 5 Filter Resonance"] = "Reso",
    ["Ch 5 Distortion Drive"] = "Driv",
    ["Ch 5 Distortion Foldback"] = "Fold",
    ["Ch 5 Distortion Bit Crush"] = "Crus",
    ["Ch 5 Reverb Size"] = "Size",
    ["Ch 5 Reverb Decay"] = "RDec",
    ["Ch 5 Delay Volume"] = "DVol",
    ["Ch 5 Delay Time"] = "Time",
    ["Ch 5 Delay Feedback"] = "Fdbk",
    ["Ch 5 LFO Wave"] = "Wave",
    ["Ch 5 LFO Rate"] = "Rate",
    ["Ch 5 LFO Destination"] = "Dest",
    ["Ch 5 LFO Scale"] = "Scal",
    ["Ch 5 Aux Mix"] = "Aux",
    ["Ch 5 Volume"] = "Vol",
    ["Ch 5 Pan"] = "Pan",
    ["Ch 6 Wave"] = "Wave",
    ["Ch 6 Pitch Coarse"] = "Coar",
    ["Ch 6 Pitch Fine"] = "Fine",
    ["Ch 6 Pitch Drop"] = "Drop",
    ["Ch 6 Envelope Attack"] = "Atta",
    ["Ch 6 Envelope Decay"] = "Deca",
    ["Ch 6 Filter Type"] = "Type",
    ["Ch 6 Filter Frequency"] = "Freq",
    ["Ch 6 Filter Resonance"] = "Reso",
    ["Ch 6 Distortion Drive"] = "Driv",
    ["Ch 6 Distortion Foldback"] = "Fold",
    ["Ch 6 Distortion Bit Crush"] = "Crus",
    ["Ch 6 Reverb Size"] = "Size",
    ["Ch 6 Reverb Decay"] = "RDec",
    ["Ch 6 Delay Volume"] = "DVol",
    ["Ch 6 Delay Time"] = "Time",
    ["Ch 6 Delay Feedback"] = "Fdbk",
    ["Ch 6 LFO Wave"] = "Wave",
    ["Ch 6 LFO Rate"] = "Rate",
    ["Ch 6 LFO Destination"] = "Dest",
    ["Ch 6 LFO Scale"] = "Scal",
    ["Ch 6 Aux Mix"] = "Aux",
    ["Ch 6 Volume"] = "Vol",
    ["Ch 6 Pan"] = "Pan",
  },
  [12] = {
    ["High Pass LFO Amount"] = "LFO",
    ["High Pass Frequency"] = "Freq",
    ["High Pass Resonance"] = "Reso",
    ["High Pass Env Amount"] = "Env",
    ["Band Pass LFO Amount"] = "LFO",
    ["Band Pass Frequency"] = "Freq",
    ["Band Pass Resonance"] = "Reso",
    ["Band Pass Env Amount"] = "Env",
    ["Low Pass LFO Amount"] = "LFO",
    ["Low Pass Frequency"] = "Freq",
    ["Low Pass Resonance"] = "Reso",
    ["Low Pass Env Amount"] = "Env",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Release"] = "Rele",
    ["High Pass Drive Amount"] = "Driv",
    ["High Pass Phaser Amount"] = "Phas",
    ["High Pass Delay Amount"] = "Dela",
    ["High Pass Volume"] = "HVol",
    ["Band Pass Drive Amount"] = "Driv",
    ["Band Pass Phaser Amount"] = "Phas",
    ["Band Pass Delay Amount"] = "Dela",
    ["Band Pass Volume"] = "BVol",
    ["Low Pass Drive Amount"] = "Driv",
    ["Low Pass Phaser Amount"] = "Phas",
    ["Low Pass Delay Amount"] = "Dela",
    ["Low Pass Volume"] = "LVol",
    ["Ducking"] = "Duck",
    ["Dry Pan"] = "Pan",
    ["Dry Volume"] = "DVol",
    ["Master Volume"] = "MVol",
    ["Pattern"] = "Ptn",
    ["Resolution"] = "Reso",
    ["Shift"] = "Shif",
    ["High Pass Pan"] = "HPan",
    ["Filter Env Attack"] = "Atta",
    ["Filter Env Decay"] = "Deca",
    ["Filter Env Release"] = "Rele",
    ["Band Pass Pan"] = "BPan",
    ["Delay Time"] = "Time",
    ["Delay Feedback"] = "DFdb",
    ["Delay Pan"] = "DPan",
    ["Low Pass Pan"] = "LPan",
    ["LFO Waveform"] = "Wave",
    ["LFO Freq"] = "Freq",
    ["Phaser Rate"] = "Rate",
    ["Phaser Feedback"] = "PFdb",
  },
  [13] = {
    ["Delay Time"] = "DTim",
    ["Synced Time"] = "STim",
    ["Feedback"] = "Fdbk",
    ["Delay Width"] = "Widt",
    ["Band Freq Shift"] = "Shif",
    ["Band Offset L-R"] = "R",
    ["Lo Cut Freq"] = "LFre",
    ["Hi Cut Freq"] = "HFre",
    ["Space Amount"] = "Spac",
    ["Space Decay"] = "Deca",
    ["Space Size"] = "Size",
    ["Space Width"] = "Widt",
    ["Dry-Wet"] = "Wet",
    ["Output Gain"] = "Gain",
    ["Delay Time L"] = "DL",
    ["Delay Time R"] = "DR",
    ["Synced Time L"] = "SL",
    ["Synced Time R"] = "SR",
    ["Time Offset L-R"] = "TR",
    ["Time Multiplier"] = "Mult",
    ["Ping Pong Pan"] = "Pan",
    ["Wobbler Amount"] = "Wobb",
    ["Ducker Amount"] = "Duck",
    ["Ducker Position"] = "DPos",
    ["Noise Position"] = "NPos",
    ["Dist Position"] = "DiPo",
    ["Digital Position"] = "Di",
    ["EQ Position"] = "EPos",
    ["Noise Amount"] = "Nois",
    ["Noise Character"] = "Char",
    ["Noise High End"] = "End",
    ["Noise Type"] = "Type",
    ["Dist Drive"] = "Driv",
    ["Dist Tone"] = "Tone",
    ["Dist Dry-Wet"] = "Wet",
    ["Rate Crush"] = "RCru",
    ["Bit Crush"] = "BCru",
    ["Digital Dry-Wet"] = "Wet",
    ["EQ Low Gain"] = "LGai",
    ["EQ Mid Gain"] = "MGai",
    ["EQ Mid Frequency"] = "Freq",
    ["EQ High Gain"] = "HGai",
    ["LFO1 Rate"] = "L1",
    ["LFO1 Synced Rate"] = "L1Sy",
    ["LFO1 Wave"] = "Wave",
    ["LFO1 Phase"] = "Phas",
    ["LFO2 Rate"] = "L2",
    ["LFO2 Synced Rate"] = "L2Sy",
    ["LFO2 Wave"] = "Wave",
    ["LFO2 Phase"] = "Phas",
    ["Follow Rise"] = "Rise",
    ["Follow Fall"] = "Fall",
    ["Follow Sensitivity"] = "Sens",
    ["Follow Source Select"] = "Fo",
    ["Macro Knob"] = "Knob",
    ["Matrix Mod1 Source"] = "MaM1",
    ["Matrix Mod2 Source"] = "MaM2",
    ["Matrix Mod3 Source"] = "MaM3",
    ["LFO1 Mod1 Dest"] = "L1M1",
    ["LFO1 Mod2 Dest"] = "L1M2",
    ["LFO1 Mod3 Dest"] = "L1M3",
    ["LFO2 Mod1 Dest"] = "L2M1",
    ["LFO2 Mod2 Dest"] = "L2M2",
    ["LFO2 Mod3 Dest"] = "L2M3",
    ["Follow Mod1 Dest"] = "FoM1",
    ["Follow Mod2 Dest"] = "FoM2",
    ["Follow Mod3 Dest"] = "FoM3",
    ["Matrix Mod1 Dest"] = "MaM1",
    ["Matrix Mod2 Dest"] = "MaM2",
    ["Matrix Mod3 Dest"] = "MaM3",
    ["LFO1 Mod1 Amt"] = "Mod1",
    ["LFO1 Mod2 Amt"] = "Mod2",
    ["LFO1 Mod3 Amt"] = "Mod3",
    ["LFO2 Mod1 Amt"] = "Mod1",
    ["LFO2 Mod2 Amt"] = "Mod2",
    ["LFO2 Mod3 Amt"] = "Mod3",
    ["Follow Mod1 Amt"] = "Mod1",
    ["Follow Mod2 Amt"] = "Mod2",
    ["Follow Mod3 Amt"] = "Mod3",
    ["Matrix Mod1 Amt"] = "Mod1",
    ["Matrix Mod2 Amt"] = "Mod2",
    ["Matrix Mod3 Amt"] = "Mod3",
  },
  [14] = {
    ["Rotary 1"] = "Rot1",
    ["Rotary 2"] = "Rot2",
    ["Rotary 3"] = "Rot3",
    ["Rotary 4"] = "Rot4",
    ["Rotary 5"] = "Rot5",
    ["Rotary 6"] = "Rot6",
    ["Rotary 7"] = "Rot7",
    ["Rotary 8"] = "Rot8",
    ["Rotary 9"] = "Rot9",
    ["Rotary 10"] = "Ro10",
    ["Rotary 11"] = "Ro11",
    ["Rotary 12"] = "Ro12",
    ["Rotary 13"] = "Ro13",
    ["Rotary 14"] = "Ro14",
    ["Rotary 15"] = "Ro15",
    ["Rotary 16"] = "Ro16",
    ["Rotary 17"] = "Ro17",
    ["Rotary 18"] = "Ro18",
    ["Rotary 19"] = "Ro19",
    ["Rotary 20"] = "Ro20",
    ["Rotary 21"] = "Ro21",
    ["Rotary 22"] = "Ro22",
    ["Rotary 23"] = "Ro23",
    ["Rotary 24"] = "Ro24",
    ["Rotary 25"] = "Ro25",
    ["Rotary 26"] = "Ro26",
    ["Rotary 27"] = "Ro27",
    ["Rotary 28"] = "Ro28",
    ["Rotary 29"] = "Ro29",
    ["Rotary 30"] = "Ro30",
    ["Rotary 31"] = "Ro31",
    ["Rotary 32"] = "Ro32",
  },
  [15] = {
    ["Input Gain"] = "Gain",
    ["HPF Frequency"] = "HFre",
    ["LPF Frequency"] = "LFre",
    ["Width"] = "Widt",
    ["Rotary 1"] = "Rot1",
    ["Rotary 2"] = "Rot2",
    ["Rotary 3"] = "Rot3",
    ["Rotary 4"] = "Rot4",
    ["Level"] = "Leve",
    ["Pan"] = "Pan",
    ["C Threshold"] = "Thre",
    ["C Ratio"] = "Rati",
    ["C Release"] = "CRel",
    ["G Threshold"] = "Thre",
    ["G Range"] = "Rang",
    ["G Hold"] = "Hold",
    ["G Release"] = "GRel",
    ["LF Gain"] = "LFGa",
    ["LMF Gain"] = "LMGa",
    ["HMF Gain"] = "HMGa",
    ["HF Gain"] = "HFGa",
    ["LF Frequency"] = "LFFr",
    ["LMF Frequency"] = "LMFr",
    ["HMF Frequency"] = "HMFr",
    ["HF Frequency"] = "HFFr",
    ["LMF Q"] = "LQ",
    ["HMF Q"] = "HQ",
    ["FX1 Send Level"] = "Sen1",
    ["FX2 Send Level"] = "Sen2",
    ["FX3 Send Level"] = "Sen3",
    ["FX4 Send Level"] = "Sen4",
    ["FX5 Send Level"] = "Sen5",
    ["FX6 Send Level"] = "Sen6",
    ["FX7 Send Level"] = "Sen7",
    ["FX8 Send Level"] = "Sen8",
  },
  [16] = {
    ["Kick Density"] = "KDen",
    ["Snare Density"] = "SDen",
    ["Hat Density"] = "HDen",
    ["Perc Density"] = "PDen",
    ["X Position"] = "XPos",
    ["Y Position"] = "YPos",
    ["Beat Map"] = "Map",
    ["Reset Step"] = "Step",
    ["Rate"] = "Rate",
    ["Shuffle"] = "Shuf",
    ["Kick Note"] = "Ki",
    ["Kick Mirror Note"] = "KiMi",
    ["Kick Mirror Velocity"] = "Vel",
    ["Snare Note"] = "Sn",
    ["Snare Mirror Note"] = "SnMi",
    ["Snare Mirror Velocity"] = "Vel",
    ["Hat Note"] = "Ha",
    ["Hat Mirror Note"] = "HaMi",
    ["Hat Mirror Velocity"] = "Vel",
    ["Perc Note"] = "Pe",
    ["Perc Mirror Note"] = "PeMi",
    ["Perc Mirror Velocity"] = "Vel",
  },
  ["Grain"] = {
    ["Filter Type"] = "Type",
    ["Filter Freq"] = "Freq",
    ["Filter Reso"] = "Reso",
    ["Master Volume"] = "Vol",
    ["Filter Env2"] = "Env2",
    ["Filter Vel"] = "FVel",
    ["Filter Kbd"] = "Kbd",
    ["Amp Attack"] = "Atta",
    ["Amp Decay"] = "Deca",
    ["Amp Sustain"] = "Sust",
    ["Amp Release"] = "Rele",
    ["Amp Gain"] = "Gain",
    ["Amp Velocity"] = "AVel",
    ["Pan"] = "Pan",
    ["Position"] = "PPos",
    ["End Pos"] = "EPos",
    ["Motion"] = "Moti",
    ["Speed"] = "Spee",
    ["Jitter"] = "Jitt",
    ["Sample Level"] = "SLvl",
    ["Oct"] = "Oct",
    ["Semi"] = "Semi",
    ["Tune"] = "Tune",
    ["Pitch Kbd"] = "Kbd",
    ["Osc Oct"] = "OOct",
    ["Osc Wave"] = "Wave",
    ["Osc Mod"] = "Mod",
    ["Osc Level"] = "OLvl",
    ["Algorithm"] = "Algo",
    ["Grain Length"] = "Leng",
    ["Rate-Spacing"] = "Spac",
    ["XFade"] = "XFad",
    ["Pan Spread"] = "Sprd",
    ["Formant"] = "Form",
    ["Formant Tune"] = "Tune",
    ["Formant Kbd"] = "Kbd",
    ["Pitch Jitter"] = "Jitt",
    ["Harm Snap"] = "Snap",
    ["Harm Filter"] = "Filt",
    ["FFT Size"] = "Size",
    ["Curve Amt"] = "Curv",
    ["Env 1 Rate"] = "Rat1",
    ["Env 2 Rate"] = "Rat2",
    ["Env 3 Rate"] = "Rat3",
    ["Env 4 Rate"] = "Rat4",
    ["Env 1 Syncrate"] = "Syn1",
    ["Env 2 Syncrate"] = "Syn2",
    ["Env 3 Syncrate"] = "Syn3",
    ["Env 4 Syncrate"] = "Syn4",
    ["Key Mode"] = "KMod",
    ["Portamento Mode"] = "PMod",
    ["Portamento"] = "Port",
    ["Pitch Bend Range"] = "Rang",
    ["Voices"] = "Voic",
    ["LFO 1 Wave"] = "Wav1",
    ["LFO 1 Rate"] = "Rat1",
    ["LFO 1 Delay"] = "Del1",
    ["LFO 1 SyncRate"] = "Syn1",
    ["LFO 2 Wave"] = "Wav2",
    ["LFO 2 Rate"] = "Rat2",
    ["LFO 2 Delay"] = "Del2",
    ["LFO 2 SyncRate"] = "Syn2",
    ["LFO 3 Wave"] = "Wav3",
    ["LFO 3 Rate"] = "Rat3",
    ["LFO 3 Delay"] = "Del3",
    ["LFO 3 SyncRate"] = "Syn3",
    ["Mod Effect Type"] = "MTyp",
    ["Mod Effect Depth"] = "Dept",
    ["Mod Effect Rate"] = "Rate",
    ["Mod Effect Spread"] = "Sprd",
    ["Mod Effect Amount"] = "MAmt",
    ["EQ Freq"] = "Freq",
    ["EQ Q"] = "Q",
    ["EQ Gain"] = "Gain",
    ["Dist Type"] = "DTyp",
    ["Dist Drive"] = "Driv",
    ["Dist Tone"] = "Tone",
    ["Dist Amount"] = "Dist",
    ["Effect Order"] = "Orde",
    ["Delay Time"] = "TTim",
    ["Delay Synced Time"] = "STim",
    ["Delay FB"] = "FB",
    ["Delay Amount"] = "Dela",
    ["Delay Pan"] = "Pan",
    ["Comp Attack"] = "Atta",
    ["Comp Threshold"] = "Thre",
    ["Comp Release"] = "Rele",
    ["Comp Ratio"] = "Rati",
    ["Reverb Decay"] = "Deca",
    ["Reverb Size"] = "Size",
    ["Reverb Damp"] = "Damp",
    ["Reverb Amount"] = "Reve",
    ["Mod1 Source"] = "Src",
    ["Mod1 Dest1 Amt"] = "Amt1",
    ["Mod1 Dest1"] = "Dst1",
    ["Mod1 Dest2 Amt"] = "Amt2",
    ["Mod2 Source"] = "Src",
    ["Mod2 Dest1 Amt"] = "Amt1",
    ["Mod2 Dest1"] = "Dst1",
    ["Mod2 Dest2 Amt"] = "Amt2",
    ["Mod3 Source"] = "Src",
    ["Mod3 Dest1 Amt"] = "Amt1",
    ["Mod3 Dest1"] = "Dst1",
    ["Mod3 Dest2 Amt"] = "Amt2",
    ["Mod4 Source"] = "Src",
    ["Mod4 Dest1 Amt"] = "Amt1",
    ["Mod4 Dest1"] = "Dst1",
    ["Mod4 Dest2 Amt"] = "Amt2",
    ["Mod5 Source"] = "Src",
    ["Mod5 Dest1 Amt"] = "Amt1",
    ["Mod5 Dest1"] = "Dst1",
    ["Mod5 Dest2 Amt"] = "Amt2",
    ["Mod6 Source"] = "Src",
    ["Mod6 Dest1 Amt"] = "Amt1",
    ["Mod6 Dest1"] = "Dst1",
    ["Mod6 Dest2 Amt"] = "Amt2",
    ["Mod7 Source"] = "Src",
    ["Mod7 Dest1 Amt"] = "Amt1",
    ["Mod7 Dest1"] = "Dst1",
    ["Mod7 Dest2 Amt"] = "Amt2",
    ["Mod8 Source"] = "Src",
    ["Mod8 Dest1 Amt"] = "Amt1",
    ["Mod8 Dest1"] = "Dst1",
    ["Mod8 Dest2 Amt"] = "Amt2",
  },
  ["Polytone"] = {
    ["Filter Reso A"] = "Reso",
    ["Filter Freq A"] = "Freq",
    ["Global LFO Rate"] = "LRat",
    ["Global LFO Level"] = "LLvl",
    ["Filter Type A"] = "Type",
    ["Filter Env Amt A"] = "Env",
    ["Filter Env Vel A"] = "Vel",
    ["Chorus Amount"] = "Chor",
    ["Amp Env Attack A"] = "Atta",
    ["Amp Env Decay A"] = "Deca",
    ["Amp Env Sustain A"] = "Sust",
    ["Amp Env Release A"] = "Rele",
    ["Reverb Amount"] = "Reve",
    ["Reverb Decay"] = "RDec",
    ["Osc 1 Tune A"] = "Tun1",
    ["Osc 1 Pitch A"] = "Pit1",
    ["Osc 1 Shape A"] = "Shp1",
    ["Osc 1 Wave A"] = "Wav1",
    ["Osc 2 Tune A"] = "Tun2",
    ["Osc 2 Pitch A"] = "Pit2",
    ["Osc 2 Shape A"] = "Shp2",
    ["Osc 2 Wave A"] = "Wav2",
    ["FM Amt A"] = "FM",
    ["FM Mod A"] = "Mod",
    ["Osc Mix A"] = "Mix",
    ["Osc Level A"] = "Lvl",
    ["Noise Level A"] = "Nois",
    ["Osc 1 Tune B"] = "Tun1",
    ["Osc 1 Pitch B"] = "Pit1",
    ["Osc 1 Shape B"] = "Shp1",
    ["Osc 1 Wave B"] = "Wav1",
    ["Osc 2 Tune B"] = "Tun2",
    ["Osc 2 Pitch B"] = "Pit2",
    ["Osc 2 Shape B"] = "Shp2",
    ["Osc 2 Wave B"] = "Wav2",
    ["Filter Reso B"] = "Reso",
    ["Filter Freq B"] = "Freq",
    ["Osc Mix B"] = "Mix",
    ["Osc Level B"] = "Lvl",
    ["Mod Env Attack A"] = "MAtt",
    ["Mod Env Release A"] = "MRel",
    ["Voice Spread A"] = "Sprd",
    ["Filter Env Attack A"] = "FAtt",
    ["Filter Env Decay A"] = "FDec",
    ["Filter Env Sustain A"] = "FSus",
    ["Filter Env Release A"] = "FRel",
  },
  ["ID8"] = {
    ["Mod Wheel"] = "Whee",
    ["Category"] = "Cate",
    ["Parameter 1"] = "Par1",
    ["Sound"] = "Soun",
    ["Parameter 2"] = "Par2",
    ["Preset"] = "Pres",
    ["Volume"] = "Vol",
  },
  ["Objekt"] = {
    ["Exciter Mix Level"] = "Exct",
    ["Modal Mix Level"] = "Modl",
    ["Obj 1 Mix Level"] = "Obj1",
    ["Obj 2 Mix Level"] = "Obj2",
    ["External Input Gain"] = "ExtG",
    ["Modal Pan"] = "MPan",
    ["Obj 1 Pan"] = "Pan1",
    ["Obj 2 Pan"] = "Pan2",
    ["Obj 1 Width"] = "Wid1",
    ["Obj 2 Width"] = "Wid2",
    ["Macro 1"] = "Mac1",
    ["Macro 2"] = "Mac2",
    ["Master Volume"] = "Vol",
    ["Impact Level"] = "Impa",
    ["Impact Vel"] = "IVel",
    ["Impact Freq"] = "Freq",
    ["Impact Click"] = "Clik",
    ["Impact Hardness"] = "Hard",
    ["Impact Hardness Vel"] = "HVel",
    ["Impact Diffuse Shape"] = "Shap",
    ["Impact Diffuse Time"] = "Time",
    ["Noise Level"] = "Nois",
    ["Noise Vel"] = "NVel",
    ["Noise Rate"] = "Rate",
    ["Noise Type"] = "Type",
    ["Env Attack"] = "Atta",
    ["Env Decay"] = "Deca",
    ["Env Sustain"] = "Sust",
    ["Env Release"] = "Rele",
    ["Modal Pitch"] = "Pitc",
    ["Modal Kbd"] = "Kbd",
    ["Modal Poles"] = "Pole",
    ["Modal Gain 1"] = "Gai1",
    ["Modal Gain 2"] = "Gai2",
    ["Modal Gain 3"] = "Gai3",
    ["Modal Gain 4"] = "Gai4",
    ["Modal Gain 5"] = "Gai5",
    ["Modal Gain 6"] = "Gai6",
    ["Modal Gain 7"] = "Gai7",
    ["Modal Gain 8"] = "Gai8",
    ["Modal Pickup Drive"] = "Driv",
    ["Modal Pickup Symmetry"] = "Symm",
    ["Modal Decay"] = "Deca",
    ["Modal Release Mute"] = "Mute",
    ["Obj 1 Collision Amount"] = "Coll",
    ["Obj 1 PitchMod Amt"] = "PMod",
    ["Obj 1 Disp Freq"] = "DFrq",
    ["Obj 1 Collision Bounce"] = "Boun",
    ["Obj 1 PitchMod Filter"] = "PFlt",
    ["Obj 1 Disp Mod"] = "DMod",
    ["Obj 1 Disp Filter"] = "DFlt",
    ["Obj 1 Damping Lo Freq"] = "Low",
    ["Obj 1 Damping Mid Freq"] = "Mid",
    ["Obj 1 Damping Hi Freq"] = "High",
    ["Obj 1 Decay"] = "Deca",
    ["Obj 1 Damping Mid Gain"] = "MGai",
    ["Obj 1 Damping Hi Slope"] = "HSlp",
    ["Obj 1 Release Mute"] = "Mute",
    ["Obj 1 Input Mix"] = "Mix",
    ["Obj 1 TrigPos"] = "TPos",
    ["Obj 1 TrigPos Rnd"] = "Rnd",
    ["Obj 1 Pitch"] = "Pitc",
    ["Obj 1 Mix Lo Cut"] = "LCut",
    ["Obj 1 Tuning"] = "Tuni",
    ["Obj 1 Key Track+"] = "KTr+",
    ["Obj 1 Keyboard Track"] = "Kbd",
    ["Obj 1 Poles"] = "Pole",
    ["Obj 1 Coupling Mode"] = "CMod",
    ["Obj 1 Coupling X-over Freq"] = "CFrq",
    ["Obj 2 Collision Amount"] = "Coll",
    ["Obj 2 PitchMod Amt"] = "PMod",
    ["Obj 2 Disp Freq"] = "DFrq",
    ["Obj 2 Collision Bounce"] = "Boun",
    ["Obj 2 PitchMod Lp"] = "PFlt",
    ["Obj 2 Disp Mod"] = "DMod",
    ["Obj 2 Disp Filter"] = "DFlt",
    ["Obj 2 Damping Lo Freq"] = "Low",
    ["Obj 2 Damping Mid Freq"] = "Mid",
    ["Obj 2 Damping Hi Freq"] = "High",
    ["Obj 2 Decay"] = "Deca",
    ["Obj 2 Damping Mid Gain"] = "MGai",
    ["Obj 2 Damping Hi Slope"] = "HSlp",
    ["Obj 2 Release Mute"] = "Mute",
    ["Obj 2 Input Mix"] = "Mix",
    ["Obj 2 TrigPos"] = "TPos",
    ["Obj 2 TrigPos Rnd"] = "Rnd",
    ["Obj 2 Pitch"] = "Pitc",
    ["Obj 2 Mix Lo Cut"] = "LCut",
    ["Obj 2 Tuning"] = "Tuni",
    ["Obj 2 Key Track+"] = "KTr+",
    ["Obj 2 Kbd"] = "Kbd",
    ["Obj 2 Poles"] = "Pole",
    ["Obj 2 Coupling Mode"] = "CMod",
    ["Obj 2 Coupling X-over Freq"] = "CFrq",
    ["LFO 1 Wave"] = "Wav1",
    ["LFO 1 Rate"] = "Rat1",
    ["LFO 1 Delay"] = "Del1",
    ["LFO 1 Sync Rate"] = "Syn1",
    ["LFO 2 Wave"] = "Wav2",
    ["LFO 2 Rate"] = "Rat2",
    ["LFO 2 Delay"] = "Del2",
    ["LFO 2 Sync Rate"] = "Syn2",
    ["Curve Length"] = "CLen",
    ["Curve Rate"] = "CRat",
    ["Curve Sync Rate"] = "CSyn",
    ["Env Delay"] = "NDel",
    ["Portamento Mode"] = "PMde",
    ["Portamento Rate"] = "Port",
    ["Pitch Bend Range"] = "Rang",
    ["Polyphony"] = "Poly",
    ["Mod1 Source"] = "Src",
    ["Mod1 Amt"] = "Amt1",
    ["Mod1 Dest"] = "Dest",
    ["Mod1 Amt2"] = "Amt2",
    ["Mod2 Source"] = "Src",
    ["Mod2 Amt"] = "Amt1",
    ["Mod2 Dest"] = "Dest",
    ["Mod2 Amt2"] = "Amt2",
    ["Mod3 Source"] = "Src",
    ["Mod3 Amt"] = "Amt1",
    ["Mod3 Dest"] = "Dest",
    ["Mod3 Amt2"] = "Amt2",
    ["Mod4 Source"] = "Src",
    ["Mod4 Amt"] = "Amt1",
    ["Mod4 Dest"] = "Dest",
    ["Mod4 Amt2"] = "Amt2",
    ["Mod5 Source"] = "Src",
    ["Mod5 Amt"] = "Amt1",
    ["Mod5 Dest"] = "Dest",
    ["Mod5 Amt2"] = "Amt2",
    ["Mod6 Source"] = "Src",
    ["Mod6 Amt"] = "Amt1",
    ["Mod6 Dest"] = "Dest",
    ["Mod6 Amt2"] = "Amt2",
    ["Mod7 Source"] = "Src",
    ["Mod7 Amt"] = "Amt1",
    ["Mod7 Dest"] = "Dest",
    ["Mod7 Amt2"] = "Amt2",
    ["Mod8 Source"] = "Src",
    ["Mod8 Amt"] = "Amt1",
    ["Mod8 Dest"] = "Dest",
    ["Mod8 Amt2"] = "Amt2",
    ["EQ Lo Gain"] = "LGai",
    ["EQ Gain"] = "GGai",
    ["EQ Hi Gain"] = "HGai",
    ["EQ Freq"] = "Freq",
    ["EQ Q"] = "Q",
    ["Effect Order"] = "Orde",
    ["Dist Type"] = "Type",
    ["Dist Drive"] = "Driv",
    ["Dist Tone"] = "Tone",
    ["Dist Amount"] = "Dist",
    ["Comp Attack"] = "Atta",
    ["Comp Release"] = "Rele",
    ["Comp Threshold"] = "Thre",
    ["Comp Ratio"] = "Rati",
    ["Delay Time"] = "TTim",
    ["Delay Synced Time"] = "STim",
    ["Delay Feedback"] = "Fdbk",
    ["Delay Amount"] = "Dela",
    ["Delay Pan"] = "Pan",
    ["Exciter EQ Freq"] = "XFrq",
    ["Exciter EQ Reso"] = "XRes",
    ["Exciter EQ Gain"] = "XGai",
    ["Reverb Type"] = "Type",
    ["Reverb Decay"] = "Deca",
    ["Reverb Hi Damp"] = "Damp",
    ["Reverb Early Reflections"] = "Refl",
    ["Reverb Level"] = "Reve",
  },
  ["Mimic"] = {
    ["Play Mode"] = "Mode",
    ["Loop Length 1"] = "LLe1",
    ["Loop Xfade 1"] = "Xfa1",
    ["Master Volume"] = "Vol",
    ["Stretch Speed 1"] = "Spe1",
    ["Stretch Mode 1"] = "SMd1",
    ["Grain Len 1"] = "GLe1",
    ["Grain Overlap 1"] = "Ove1",
    ["Algorithm"] = "Algo",
    ["Voice Formant 1"] = "For1",
    ["Grain Jitter 1"] = "Jit1",
    ["Portamento Rate 1"] = "Port",
    ["Squeeze 1"] = "Squ1",
    ["Effect Mod 1"] = "EMd1",
    ["Effect Mix 1"] = "Mix1",
    ["Start Pos 1"] = "SPo1",
    ["End Pos 1"] = "EPo1",
    ["Pitch Semi 1"] = "Sem1",
    ["Tune 1"] = "Tun1",
    ["Filter Freq 1"] = "Fre1",
    ["Filter Reso 1"] = "Res1",
    ["Filter Env 1"] = "Env1",
    ["Filter Type 1"] = "Typ1",
    ["Amp Attack 1"] = "Att1",
    ["Amp Decay 1"] = "Dec1",
    ["Amp Sustain 1"] = "Sus1",
    ["Amp Release 1"] = "Rel1",
    ["Amp Gain 1"] = "Gai1",
    ["Pan 1"] = "Pan1",
    ["Send1 1"] = "Sen1",
    ["Send2 1"] = "Sen2",
    ["Start Pos 2"] = "SPo2",
    ["End Pos 2"] = "EPo2",
    ["Pitch Semi 2"] = "Sem2",
    ["Tune 2"] = "Tun2",
    ["Filter Freq 2"] = "Fre2",
    ["Filter Reso 2"] = "Res2",
    ["Filter Env 2"] = "Env2",
    ["Filter Type 2"] = "Typ2",
    ["Amp Attack 2"] = "Att2",
    ["Amp Decay 2"] = "Dec2",
    ["Amp Sustain 2"] = "Sus2",
    ["Amp Release 2"] = "Rel2",
    ["Amp Gain 2"] = "Gai2",
    ["Pan 2"] = "Pan2",
    ["Send1 2"] = "Sen1",
    ["Send2 2"] = "Sen2",
    ["Start Pos 3"] = "SPo3",
    ["End Pos 3"] = "EPo3",
    ["Pitch Semi 3"] = "Sem3",
    ["Tune 3"] = "Tun3",
    ["Filter Freq 3"] = "Fre3",
    ["Filter Reso 3"] = "Res3",
    ["Filter Env 3"] = "Env3",
    ["Filter Type 3"] = "Typ3",
    ["Amp Attack 3"] = "Att3",
    ["Amp Decay 3"] = "Dec3",
    ["Amp Sustain 3"] = "Sus3",
    ["Amp Release 3"] = "Rel3",
    ["Amp Gain 3"] = "Gai3",
    ["Pan 3"] = "Pan3",
    ["Send1 3"] = "Sen1",
    ["Send2 3"] = "Sen2",
    ["Start Pos 4"] = "SPo4",
    ["End Pos 4"] = "EPo4",
    ["Pitch Semi 4"] = "Sem4",
    ["Tune 4"] = "Tun4",
    ["Filter Freq 4"] = "Fre4",
    ["Filter Reso 4"] = "Res4",
    ["Filter Env 4"] = "Env4",
    ["Filter Type 4"] = "Typ4",
    ["Amp Attack 4"] = "Att4",
    ["Amp Decay 4"] = "Dec4",
    ["Amp Sustain 4"] = "Sus4",
    ["Amp Release 4"] = "Rel4",
    ["Amp Gain 4"] = "Gai4",
    ["Pan 4"] = "Pan4",
    ["Send1 4"] = "Sen1",
    ["Send2 4"] = "Sen2",
    ["Start Pos 5"] = "SPo5",
    ["End Pos 5"] = "EPo5",
    ["Pitch Semi 5"] = "Sem5",
    ["Tune 5"] = "Tun5",
    ["Filter Freq 5"] = "Fre5",
    ["Filter Reso 5"] = "Res5",
    ["Filter Env 5"] = "Env5",
    ["Filter Type 5"] = "Typ5",
    ["Amp Attack 5"] = "Att5",
    ["Amp Decay 5"] = "Dec5",
    ["Amp Sustain 5"] = "Sus5",
    ["Amp Release 5"] = "Rel5",
    ["Amp Gain 5"] = "Gai5",
    ["Pan 5"] = "Pan5",
    ["Send1 5"] = "Sen1",
    ["Send2 5"] = "Sen2",
    ["Start Pos 6"] = "SPo6",
    ["End Pos 6"] = "EPo6",
    ["Pitch Semi 6"] = "Sem6",
    ["Tune 6"] = "Tun6",
    ["Filter Freq 6"] = "Fre6",
    ["Filter Reso 6"] = "Res6",
    ["Filter Env 6"] = "Env6",
    ["Filter Type 6"] = "Typ6",
    ["Amp Attack 6"] = "Att6",
    ["Amp Decay 6"] = "Dec6",
    ["Amp Sustain 6"] = "Sus6",
    ["Amp Release 6"] = "Rel6",
    ["Amp Gain 6"] = "Gai6",
    ["Pan 6"] = "Pan6",
    ["Send1 6"] = "Sen1",
    ["Send2 6"] = "Sen2",
    ["Start Pos 7"] = "SPo7",
    ["End Pos 7"] = "EPo7",
    ["Pitch Semi 7"] = "Sem7",
    ["Tune 7"] = "Tun7",
    ["Filter Freq 7"] = "Fre7",
    ["Filter Reso 7"] = "Res7",
    ["Filter Env 7"] = "Env7",
    ["Filter Type 7"] = "Typ7",
    ["Amp Attack 7"] = "Att7",
    ["Amp Decay 7"] = "Dec7",
    ["Amp Sustain 7"] = "Sus7",
    ["Amp Release 7"] = "Rel7",
    ["Amp Gain 7"] = "Gai7",
    ["Pan 7"] = "Pan7",
    ["Send1 7"] = "Sen1",
    ["Send2 7"] = "Sen2",
    ["Start Pos 8"] = "SPo8",
    ["End Pos 8"] = "EPo8",
    ["Pitch Semi 8"] = "Sem8",
    ["Tune 8"] = "Tun8",
    ["Filter Freq 8"] = "Fre8",
    ["Filter Reso 8"] = "Res8",
    ["Filter Env 8"] = "Env8",
    ["Filter Type 8"] = "Typ8",
    ["Amp Attack 8"] = "Att8",
    ["Amp Decay 8"] = "Dec8",
    ["Amp Sustain 8"] = "Sus8",
    ["Amp Release 8"] = "Rel8",
    ["Amp Gain 8"] = "Gai8",
    ["Pan 8"] = "Pan8",
    ["Send1 8"] = "Sen1",
    ["Send2 8"] = "Sen2",
    ["Filter Drive 1"] = "Dri1",
    ["Filter Kbd 1"] = "Kbd1",
    ["Filter Vel 1"] = "FVe1",
    ["Amp Velocity 1"] = "AVe1",
    ["Filter Attack 1"] = "Att1",
    ["Filter Decay 1"] = "Dec1",
    ["Filter Sustain 1"] = "Sus1",
    ["Filter Release 1"] = "Rel1",
    ["LFO Wave 1"] = "Wav1",
    ["LFO Rate 1"] = "RRa1",
    ["LFO Delay 1"] = "Del1",
    ["LFO Synced Rate 1"] = "SRa1",
    ["Pitch LFOAmt 1"] = "LFO1",
    ["Lo Cut 1"] = "LCu1",
    ["Hi Cut 1"] = "HCu1",
  },
  ["Redrum"] = {
    ["Drum 1 Level"] = "Dru1",
    ["Drum 2 Level"] = "Dru2",
    ["Drum 3 Level"] = "Dru3",
    ["Drum 4 Level"] = "Dru4",
    ["Drum 5 Level"] = "Dru5",
    ["Drum 6 Level"] = "Dru6",
    ["Drum 7 Level"] = "Dru7",
    ["Drum 8 Level"] = "Dru8",
    ["Drum 9 Level"] = "Dru9",
    ["Drum 10 Level"] = "Dr10",
    ["Master Level"] = "Mast",
    ["Steps"] = "Step",
    ["Resolution"] = "Reso",
    ["Flam Amount"] = "Flam",
    ["Pattern Select in Bank"] = "PBan",
    ["Bank Select"] = "BBan",
    ["Selected Drum"] = "Drum",
    ["Remote Start Step"] = "RSte",
    ["Edit Steps"] = "ESte",
    ["Edit Accent"] = "Acce",
    ["Selected Drum Step 1"] = "Ste1",
    ["Selected Drum Step 2"] = "Ste2",
    ["Selected Drum Step 3"] = "Ste3",
    ["Selected Drum Step 4"] = "Ste4",
    ["Selected Drum Step 5"] = "Ste5",
    ["Selected Drum Step 6"] = "Ste6",
    ["Selected Drum Step 7"] = "Ste7",
    ["Selected Drum Step 8"] = "Ste8",
    ["Selected Drum Step 9"] = "Ste9",
    ["Selected Drum Step 10"] = "St10",
    ["Selected Drum Step 11"] = "St11",
    ["Selected Drum Step 12"] = "St12",
    ["Selected Drum Step 13"] = "St13",
    ["Selected Drum Step 14"] = "St14",
    ["Selected Drum Step 15"] = "St15",
    ["Selected Drum Step 16"] = "St16",
    ["Drum 1 Send 1 Amount"] = "Sen1",
    ["Drum 1 Send 2 Amount"] = "Sen2",
    ["Drum 1 Pan"] = "Pan",
    ["Drum 1 Vel to Level"] = "VLvl",
    ["Drum 1 Length"] = "Leng",
    ["Drum 1 Pitch"] = "Pitc",
    ["Drum 1 Tone"] = "Tone",
    ["Drum 1 Vel to Tone"] = "VTon",
    ["Drum 2 Send 1 Amount"] = "Sen1",
    ["Drum 2 Send 2 Amount"] = "Sen2",
    ["Drum 2 Pan"] = "Pan",
    ["Drum 2 Vel to Level"] = "VLvl",
    ["Drum 2 Length"] = "Leng",
    ["Drum 2 Pitch"] = "Pitc",
    ["Drum 2 Tone"] = "Tone",
    ["Drum 2 Vel to Tone"] = "VTon",
    ["Drum 3 Send 1 Amount"] = "Sen1",
    ["Drum 3 Send 2 Amount"] = "Sen2",
    ["Drum 3 Pan"] = "Pan",
    ["Drum 3 Vel to Level"] = "VLvl",
    ["Drum 3 Length"] = "Leng",
    ["Drum 3 Pitch"] = "Pitc",
    ["Drum 3 Sample Start"] = "SSta",
    ["Drum 3 Vel to Sample Start"] = "VSta",
    ["Drum 4 Send 1 Amount"] = "Sen1",
    ["Drum 4 Send 2 Amount"] = "Sen2",
    ["Drum 4 Pan"] = "Pan",
    ["Drum 4 Vel to Level"] = "VLvl",
    ["Drum 4 Length"] = "Leng",
    ["Drum 4 Pitch"] = "Pitc",
    ["Drum 4 Sample Start"] = "SSta",
    ["Drum 4 Vel to Sample Start"] = "VSta",
    ["Drum 5 Send 1 Amount"] = "Sen1",
    ["Drum 5 Send 2 Amount"] = "Sen2",
    ["Drum 5 Pan"] = "Pan",
    ["Drum 5 Vel to Level"] = "VLvl",
    ["Drum 5 Length"] = "Leng",
    ["Drum 5 Pitch"] = "Pitc",
    ["Drum 5 Sample Start"] = "SSta",
    ["Drum 5 Vel to Sample Start"] = "VSta",
    ["Drum 6 Send 1 Amount"] = "Sen1",
    ["Drum 6 Send 2 Amount"] = "Sen2",
    ["Drum 6 Pan"] = "Pan",
    ["Drum 6 Vel to Level"] = "VLvl",
    ["Drum 6 Length"] = "Leng",
    ["Drum 6 Pitch"] = "Pitc",
    ["Drum 6 Pitch Bend Amount"] = "PBen",
    ["Drum 6 Vel to Pitch Bend"] = "VBen",
    ["Drum 7 Send 1 Amount"] = "Sen1",
    ["Drum 7 Send 2 Amount"] = "Sen2",
    ["Drum 7 Pan"] = "Pan",
    ["Drum 7 Vel to Level"] = "VLvl",
    ["Drum 7 Length"] = "Leng",
    ["Drum 7 Pitch"] = "Pitc",
    ["Drum 7 Pitch Bend Amount"] = "PBen",
    ["Drum 7 Vel to Pitch Bend"] = "VBen",
    ["Drum 8 Send 1 Amount"] = "Sen1",
    ["Drum 8 Send 2 Amount"] = "Sen2",
    ["Drum 8 Pan"] = "Pan",
    ["Drum 8 Vel to Level"] = "VLvl",
    ["Drum 8 Length"] = "Leng",
    ["Drum 8 Pitch"] = "Pitc",
    ["Drum 8 Sample Start"] = "SSta",
    ["Drum 8 Vel to Sample Start"] = "VSta",
    ["Drum 9 Send 1 Amount"] = "Sen1",
    ["Drum 9 Send 2 Amount"] = "Sen2",
    ["Drum 9 Pan"] = "Pan",
    ["Drum 9 Vel to Level"] = "VLvl",
    ["Drum 9 Length"] = "Leng",
    ["Drum 9 Pitch"] = "Pitc",
    ["Drum 9 Sample Start"] = "SSta",
    ["Drum 9 Vel to Sample Start"] = "VSta",
    ["Drum 10 Send 1 Amount"] = "Sen1",
    ["Drum 10 Send 2 Amount"] = "Sen2",
    ["Drum 10 Pan"] = "Pan",
    ["Drum 10 Vel to Level"] = "VLvl",
    ["Drum 10 Length"] = "Leng",
    ["Drum 10 Pitch"] = "Pitc",
    ["Drum 10 Tone"] = "Tone",
    ["Drum 10 Vel to Tone"] = "VTon",
  },
  ["NN19"] = {
    ["Filter Freq"] = "Freq",
    ["Filter Res"] = "Reso",
    ["Filter Mode"] = "Mode",
    ["Filter Env Amount"] = "Env",
    ["Filter Env Attack"] = "FAtt",
    ["Filter Env Decay"] = "FDec",
    ["Filter Env Sustain"] = "FSus",
    ["Filter Env Release"] = "FRel",
    ["Amp Env Attack"] = "Atta",
    ["Amp Env Decay"] = "Deca",
    ["Amp Env Sustain"] = "Sust",
    ["Amp Env Release"] = "Rele",
    ["Filter Kbd Track"] = "Trac",
    ["Master Level"] = "Mast",
    ["Portamento"] = "Port",
    ["Polyphony"] = "Poly",
    ["Sample Start"] = "Star",
    ["Osc Octave"] = "Octa",
    ["Stereo Spread"] = "Sprd",
    ["Spread Mode"] = "Mode",
    ["Osc Semitone"] = "Semi",
    ["LFO Rate"] = "Rate",
    ["LFO Amount"] = "Amt",
    ["Osc Env Amount"] = "Env",
    ["Osc Fine Tune"] = "Tune",
    ["LFO Wave"] = "Wave",
    ["LFO Dest"] = "Dest",
    ["Pitch Bend Range"] = "Rang",
    ["Mod Wheel"] = "Whee",
    ["Filter Freq Ext Mod"] = "XFrq",
    ["LFO Ext Mod"] = "XLFO",
    ["Amp Ext Mod"] = "XAmp",
    ["Ext Mod Select"] = "ESel",
    ["Filter Freq Mod Wheel Amount"] = "WFrq",
    ["Filter Res Mod Wheel Amount"] = "WRes",
    ["Filter Decay Mod Wheel Amount"] = "WDec",
    ["Amp Mod Wheel Amount"] = "WAmp",
    ["LFO Mod Wheel Amount"] = "WLFO",
    ["Filter Env Vel Amount"] = "VEnv",
    ["Filter Decay Vel Amount"] = "VDec",
    ["Amp Vel Amount"] = "VAmp",
    ["Amp Attack Vel Amount"] = "VAtt",
    ["Sample Start Vel Amount"] = "VSta",
  },
  ["Ring5"] = {
    ["Freq"] = "Freq",
    ["Structure"] = "Stru",
    ["Brightness"] = "Brig",
    ["Damping"] = "Damp",
    ["Position"] = "Pos",
    ["Model"] = "Mode",
    ["Polyphony"] = "Poly",
    ["Env Attack"] = "Atta",
    ["Env Decay"] = "Deca",
    ["Env Depth"] = "Dept",
    ["Env Dest"] = "Dest",
    ["Volume"] = "Vol",
    ["LFO Rate"] = "Rate",
    ["LFO Depth"] = "Dept",
    ["Bend Range"] = "Rang",
    ["MW Dest"] = "MDes",
    ["LFO Wave"] = "Wave",
    ["LFO Dest"] = "LDes",
    ["Mod Wheel"] = "Whee",
    ["MW Amount"] = "MW",
  },
  ["Multiplex"] = {
    ["Pattern Select"] = "Ptn",
    ["Steps"] = "Step",
    ["Rate"] = "Rate",
    ["Shift"] = "Shif",
    ["Density"] = "Dens",
    ["Spread"] = "Sprd",
    ["Arp"] = "Arp",
    ["Vary"] = "Vary",
    ["Shuffle"] = "Shuf",
    ["Nudge"] = "Nudg",
    ["Length"] = "Leng",
    ["Velocity"] = "Vel",
    ["Root Note"] = "Root",
    ["Scale"] = "Scal",
    ["Gate Source"] = "Gate",
    ["Env Low"] = "Low",
    ["Env High"] = "High",
    ["Threshold"] = "Thre",
    ["Env Attack"] = "Atta",
    ["Env Release"] = "Rele",
  },
  ["Bassline"] = {
    ["Playback Mode"] = "Mode",
    ["Pattern Select"] = "Ptn",
    ["Octave"] = "Octa",
    ["Pattern 1 Note Range"] = "Ran1",
    ["Pattern 2 Note Range"] = "Ran2",
    ["Pattern 3 Note Range"] = "Ran3",
    ["Pattern 4 Note Range"] = "Ran4",
    ["Pattern 5 Note Range"] = "Ran5",
    ["Pattern 6 Note Range"] = "Ran6",
    ["Pattern 7 Note Range"] = "Ran7",
    ["Pattern 8 Note Range"] = "Ran8",
    ["Pattern 1 OnBeat Velocity"] = "OnVl",
    ["Pattern 1 OnBeat Source"] = "OnSo",
    ["Pattern 1 OffBeat Source"] = "OfSo",
    ["Pattern 1 OffBeat Velocity"] = "OfVl",
    ["Pattern 1 OnBeat Note Length"] = "OnLn",
    ["Pattern 1 Root Note"] = "Root",
    ["Pattern 1 Minorness"] = "Mino",
    ["Pattern 1 OffBeat Note Length"] = "OfLn",
    ["Pattern 1 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 1 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 1 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 1 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 1 Steps"] = "Step",
    ["Pattern 1 Shift"] = "Shif",
    ["Pattern 1 Rate"] = "Rate",
    ["Pattern 1 Shuffle"] = "Shuf",
    ["Pattern 2 OnBeat Velocity"] = "OnVl",
    ["Pattern 2 OnBeat Source"] = "OnSo",
    ["Pattern 2 OffBeat Source"] = "OfSo",
    ["Pattern 2 OffBeat Velocity"] = "OfVl",
    ["Pattern 2 OnBeat Note Length"] = "OnLn",
    ["Pattern 2 Root Note"] = "Root",
    ["Pattern 2 Minorness"] = "Mino",
    ["Pattern 2 OffBeat Note Length"] = "OfLn",
    ["Pattern 2 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 2 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 2 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 2 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 2 Steps"] = "Step",
    ["Pattern 2 Shift"] = "Shif",
    ["Pattern 2 Rate"] = "Rate",
    ["Pattern 2 Shuffle"] = "Shuf",
    ["Pattern 3 OnBeat Velocity"] = "OnVl",
    ["Pattern 3 OnBeat Source"] = "OnSo",
    ["Pattern 3 OffBeat Source"] = "OfSo",
    ["Pattern 3 OffBeat Velocity"] = "OfVl",
    ["Pattern 3 OnBeat Note Length"] = "OnLn",
    ["Pattern 3 Root Note"] = "Root",
    ["Pattern 3 Minorness"] = "Mino",
    ["Pattern 3 OffBeat Note Length"] = "OfLn",
    ["Pattern 3 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 3 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 3 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 3 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 3 Steps"] = "Step",
    ["Pattern 3 Shift"] = "Shif",
    ["Pattern 3 Rate"] = "Rate",
    ["Pattern 3 Shuffle"] = "Shuf",
    ["Pattern 4 OnBeat Velocity"] = "OnVl",
    ["Pattern 4 OnBeat Source"] = "OnSo",
    ["Pattern 4 OffBeat Source"] = "OfSo",
    ["Pattern 4 OffBeat Velocity"] = "OfVl",
    ["Pattern 4 OnBeat Note Length"] = "OnLn",
    ["Pattern 4 Root Note"] = "Root",
    ["Pattern 4 Minorness"] = "Mino",
    ["Pattern 4 OffBeat Note Length"] = "OfLn",
    ["Pattern 4 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 4 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 4 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 4 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 4 Steps"] = "Step",
    ["Pattern 4 Shift"] = "Shif",
    ["Pattern 4 Rate"] = "Rate",
    ["Pattern 4 Shuffle"] = "Shuf",
    ["Pattern 5 OnBeat Velocity"] = "OnVl",
    ["Pattern 5 OnBeat Source"] = "OnSo",
    ["Pattern 5 OffBeat Source"] = "OfSo",
    ["Pattern 5 OffBeat Velocity"] = "OfVl",
    ["Pattern 5 OnBeat Note Length"] = "OnLn",
    ["Pattern 5 Root Note"] = "Root",
    ["Pattern 5 Minorness"] = "Mino",
    ["Pattern 5 OffBeat Note Length"] = "OfLn",
    ["Pattern 5 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 5 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 5 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 5 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 5 Steps"] = "Step",
    ["Pattern 5 Shift"] = "Shif",
    ["Pattern 5 Rate"] = "Rate",
    ["Pattern 5 Shuffle"] = "Shuf",
    ["Pattern 6 OnBeat Velocity"] = "OnVl",
    ["Pattern 6 OnBeat Source"] = "OnSo",
    ["Pattern 6 OffBeat Source"] = "OfSo",
    ["Pattern 6 OffBeat Velocity"] = "OfVl",
    ["Pattern 6 OnBeat Note Length"] = "OnLn",
    ["Pattern 6 Root Note"] = "Root",
    ["Pattern 6 Minorness"] = "Mino",
    ["Pattern 6 OffBeat Note Length"] = "OfLn",
    ["Pattern 6 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 6 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 6 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 6 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 6 Steps"] = "Step",
    ["Pattern 6 Shift"] = "Shif",
    ["Pattern 6 Rate"] = "Rate",
    ["Pattern 6 Shuffle"] = "Shuf",
    ["Pattern 7 OnBeat Velocity"] = "OnVl",
    ["Pattern 7 OnBeat Source"] = "OnSo",
    ["Pattern 7 OffBeat Source"] = "OfSo",
    ["Pattern 7 OffBeat Velocity"] = "OfVl",
    ["Pattern 7 OnBeat Note Length"] = "OnLn",
    ["Pattern 7 Root Note"] = "Root",
    ["Pattern 7 Minorness"] = "Mino",
    ["Pattern 7 OffBeat Note Length"] = "OfLn",
    ["Pattern 7 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 7 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 7 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 7 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 7 Steps"] = "Step",
    ["Pattern 7 Shift"] = "Shif",
    ["Pattern 7 Rate"] = "Rate",
    ["Pattern 7 Shuffle"] = "Shuf",
    ["Pattern 8 OnBeat Velocity"] = "OnVl",
    ["Pattern 8 OnBeat Source"] = "OnSo",
    ["Pattern 8 OffBeat Source"] = "OfSo",
    ["Pattern 8 OffBeat Velocity"] = "OfVl",
    ["Pattern 8 OnBeat Note Length"] = "OnLn",
    ["Pattern 8 Root Note"] = "Root",
    ["Pattern 8 Minorness"] = "Mino",
    ["Pattern 8 OffBeat Note Length"] = "OfLn",
    ["Pattern 8 OnBeat Variator Shape"] = "OnSh",
    ["Pattern 8 OnBeat Variator Amount"] = "OnAm",
    ["Pattern 8 OffBeat Variator Amount"] = "OfAm",
    ["Pattern 8 OffBeat Variator Shape"] = "OfSh",
    ["Pattern 8 Steps"] = "Step",
    ["Pattern 8 Shift"] = "Shif",
    ["Pattern 8 Rate"] = "Rate",
    ["Pattern 8 Shuffle"] = "Shuf",
  },
  ["ChordSeq"] = {
    ["Pattern Select"] = "Ptn",
    ["Octave Shift"] = "Shif",
    ["P1 Velocity Adjust"] = "Vel",
    ["P1 Humanize Velocity"] = "HVel",
    ["P1 Humanize Timing"] = "HTim",
    ["P1 Remove Bass Below Note"] = "Bass",
    ["P2 Velocity Adjust"] = "Vel",
    ["P2 Humanize Velocity"] = "HVel",
    ["P2 Humanize Timing"] = "HTim",
    ["P2 Remove Bass Below Note"] = "Bass",
    ["P3 Velocity Adjust"] = "Vel",
    ["P3 Humanize Velocity"] = "HVel",
    ["P3 Humanize Timing"] = "HTim",
    ["P3 Remove Bass Below Note"] = "Bass",
    ["P4 Velocity Adjust"] = "Vel",
    ["P4 Humanize Velocity"] = "HVel",
    ["P4 Humanize Timing"] = "HTim",
    ["P4 Remove Bass Below Note"] = "Bass",
    ["P5 Velocity Adjust"] = "Vel",
    ["P5 Humanize Velocity"] = "HVel",
    ["P5 Humanize Timing"] = "HTim",
    ["P5 Remove Bass Below Note"] = "Bass",
    ["P6 Velocity Adjust"] = "Vel",
    ["P6 Humanize Velocity"] = "HVel",
    ["P6 Humanize Timing"] = "HTim",
    ["P6 Remove Bass Below Note"] = "Bass",
    ["P7 Velocity Adjust"] = "Vel",
    ["P7 Humanize Velocity"] = "HVel",
    ["P7 Humanize Timing"] = "HTim",
    ["P7 Remove Bass Below Note"] = "Bass",
    ["P8 Velocity Adjust"] = "Vel",
    ["P8 Humanize Velocity"] = "HVel",
    ["P8 Humanize Timing"] = "HTim",
    ["P8 Remove Bass Below Note"] = "Bass",
  },
  ["DualArp"] = {
    ["Rate 1"] = "Rat1",
    ["Octaves 1"] = "Oct1",
    ["Direction 1"] = "Dir1",
    ["Arp Steps 1"] = "ASt1",
    ["Shift Step 1"] = "SSt1",
    ["Transpose 1"] = "Trn1",
    ["Gate Length 1"] = "Len1",
    ["Pattern Select"] = "Ptn",
    ["Rate 2"] = "Rat2",
    ["Octaves 2"] = "Oct2",
    ["Direction 2"] = "Dir2",
    ["Arp Steps 2"] = "ASt2",
    ["Shift Step 2"] = "SSt2",
    ["Transpose 2"] = "Trn2",
    ["Gate Length 2"] = "Len2",
    ["Low Key 1"] = "LKe1",
    ["High Key 1"] = "HKe1",
    ["Low Key 2"] = "LKe2",
    ["High Key 2"] = "HKe2",
  },
  ["Euclid"] = {
    ["Steps"] = "Step",
    ["Low Key"] = "LKey",
    ["High Key"] = "HKey",
    ["Density"] = "Dens",
    ["Offset"] = "Offs",
    ["Rate"] = "Rate",
    ["Shuffle"] = "Shuf",
    ["Slide"] = "Slid",
    ["Note Length"] = "Leng",
    ["Velocity"] = "Vel",
    ["Hit 01"] = "Hit1",
    ["Hit 02"] = "Hit2",
    ["Hit 03"] = "Hit3",
    ["Hit 04"] = "Hit4",
    ["Hit 05"] = "Hit5",
    ["Hit 06"] = "Hit6",
    ["Hit 07"] = "Hit7",
    ["Hit 08"] = "Hit8",
    ["Hit 09"] = "Hit9",
    ["Hit 10"] = "Hi10",
    ["Hit 11"] = "Hi11",
    ["Hit 12"] = "Hi12",
    ["Hit 13"] = "Hi13",
    ["Hit 14"] = "Hi14",
    ["Hit 15"] = "Hi15",
    ["Hit 16"] = "Hi16",
    ["Velocity 01"] = "Vel1",
    ["Velocity 02"] = "Vel2",
    ["Velocity 03"] = "Vel3",
    ["Velocity 04"] = "Vel4",
    ["Velocity 05"] = "Vel5",
    ["Velocity 06"] = "Vel6",
    ["Velocity 07"] = "Vel7",
    ["Velocity 08"] = "Vel8",
    ["Velocity 09"] = "Vel9",
    ["Velocity 10"] = "Ve10",
    ["Velocity 11"] = "Ve11",
    ["Velocity 12"] = "Ve12",
    ["Velocity 13"] = "Ve13",
    ["Velocity 14"] = "Ve14",
    ["Velocity 15"] = "Ve15",
    ["Velocity 16"] = "Ve16",
    ["Velocity 17"] = "Ve17",
    ["Velocity 18"] = "Ve18",
    ["Velocity 19"] = "Ve19",
    ["Velocity 20"] = "Ve20",
    ["Velocity 21"] = "Ve21",
    ["Velocity 22"] = "Ve22",
    ["Velocity 23"] = "Ve23",
    ["Velocity 24"] = "Ve24",
    ["Velocity 25"] = "Ve25",
    ["Velocity 26"] = "Ve26",
    ["Velocity 27"] = "Ve27",
    ["Velocity 28"] = "Ve28",
    ["Velocity 29"] = "Ve29",
    ["Velocity 30"] = "Ve30",
    ["Velocity 31"] = "Ve31",
    ["Velocity 32"] = "Ve32",
  },
  ["DrumSeq"] = {
    ["Pattern Select"] = "Ptn",
    ["Key1"] = "Key1",
    ["Key2"] = "Key2",
    ["Key3"] = "Key3",
    ["Key4"] = "Key4",
    ["Key5"] = "Key5",
    ["Key6"] = "Key6",
    ["Key7"] = "Key7",
    ["Key8"] = "Key8",
    ["Shuffle 1"] = "Shu1",
    ["Shuffle 2"] = "Shu2",
    ["Shuffle 3"] = "Shu3",
    ["Shuffle 4"] = "Shu4",
    ["Reset 1"] = "Res1",
    ["Reset 2"] = "Res2",
    ["Reset 3"] = "Res3",
    ["Reset 4"] = "Res4",
    ["Shuffle 5"] = "Shu5",
    ["Shuffle 6"] = "Shu6",
    ["Shuffle 7"] = "Shu7",
    ["Shuffle 8"] = "Shu8",
    ["Reset 5"] = "Res5",
    ["Reset 6"] = "Res6",
    ["Reset 7"] = "Res7",
    ["Reset 8"] = "Res8",
  },
  ["Matrix"] = {
    ["Pattern Select"] = "Ptn",
    ["Resolution"] = "Reso",
    ["Bank Select"] = "Bank",
  },
  ["Sidechain"] = {
    ["Effect Mode"] = "Mode",
    ["Attack Shape"] = "ASha",
    ["Slide"] = "Slid",
    ["Release Shape"] = "RSha",
    ["Rate"] = "Rate",
    ["Attack Time"] = "ATim",
    ["Hold Time"] = "HTim",
    ["Release Time"] = "RTim",
    ["Ducking Amount"] = "Duck",
    ["Trig Threshold"] = "Thre",
    ["Trig MIDI Note"] = "Note",
    ["Master Volume"] = "Vol",
    ["Sidechain Gain"] = "Gain",
    ["Sidechain Lo Cut"] = "LCut",
    ["Sidechain Hi Cut"] = "HCut",
    ["Sidechain Threshold"] = "Thre",
    ["Sidechain Attack"] = "Atta",
    ["Sidechain Release"] = "Rele",
    ["Ratio"] = "Rati",
    ["X-Over Frequency"] = "Freq",
  },
  ["Bead5"] = {
    ["Feedback"] = "Fdbk",
    ["Time"] = "Time",
    ["Size"] = "Size",
    ["Density"] = "Dens",
    ["Shape"] = "Shap",
    ["Pitch"] = "Pitc",
    ["Dry/Wet"] = "Wet",
    ["Reverb"] = "Reve",
    ["Input Gain"] = "Gain",
    ["Level"] = "Leve",
    ["Synth Bank"] = "Bank",
    ["Quality"] = "Qual",
    ["Sync Division"] = "Divi",
    ["Time Amount"] = "Time",
    ["Size Amount"] = "Size",
    ["Shape Amount"] = "Shap",
    ["Pitch Amount"] = "Pitc",
  },
  ["Screenprint"] = {
    ["Density"] = "Dens",
    ["Feel"] = "Feel",
    ["Dynamics"] = "Dyn",
    ["Nudge"] = "Nudg",
    ["Pattern"] = "Ptn",
    ["Fill"] = "Fill",
    ["Fill Amount"] = "FAmt",
    ["Gate Amount"] = "GAmt",
    ["Mutate"] = "Mut",
    ["Morph X"] = "X",
    ["Morph Y"] = "Y",
    ["Kit"] = "Kit",
    ["Morph Kick Density"] = "Kick",
    ["Morph Snare Density"] = "Snar",
    ["Morph Closed Hat Density"] = "CHat",
    ["Morph Open Hat Density"] = "OHat",
    ["Morph Perc Density"] = "Perc",
    ["Morph Clap Density"] = "Clap",
    ["Morph Cymbal Density"] = "Cymb",
    ["Morph Low Perc Density"] = "LPrc",
    ["Morph Spread"] = "Sprd",
    ["Kick Density 1"] = "Kick",
    ["Snare Density 1"] = "Snar",
    ["Closed Hat Density 1"] = "CHat",
    ["Open Hat Density 1"] = "OHat",
    ["Perc Density 1"] = "Perc",
    ["Clap Density 1"] = "Clap",
    ["Cymbal Density 1"] = "Cymb",
    ["Low Perc Density 1"] = "LPrc",
    ["Bars 1"] = "Bar1",
    ["Tempo 1"] = "Tmp1",
    ["Rotate 1"] = "Rot1",
    ["Spread 1"] = "Spr1",
    ["Shuffle 1"] = "Shu1",
    ["Kick Density 2"] = "Kick",
    ["Snare Density 2"] = "Snar",
    ["Closed Hat Density 2"] = "CHat",
    ["Open Hat Density 2"] = "OHat",
    ["Perc Density 2"] = "Perc",
    ["Clap Density 2"] = "Clap",
    ["Cymbal Density 2"] = "Cymb",
    ["Low Perc Density 2"] = "LPrc",
    ["Bars 2"] = "Bar2",
    ["Tempo 2"] = "Tmp2",
    ["Rotate 2"] = "Rot2",
    ["Spread 2"] = "Spr2",
    ["Shuffle 2"] = "Shu2",
    ["Kick Density 3"] = "Kick",
    ["Snare Density 3"] = "Snar",
    ["Closed Hat Density 3"] = "CHat",
    ["Open Hat Density 3"] = "OHat",
    ["Perc Density 3"] = "Perc",
    ["Clap Density 3"] = "Clap",
    ["Cymbal Density 3"] = "Cymb",
    ["Low Perc Density 3"] = "LPrc",
    ["Bars 3"] = "Bar3",
    ["Tempo 3"] = "Tmp3",
    ["Rotate 3"] = "Rot3",
    ["Spread 3"] = "Spr3",
    ["Shuffle 3"] = "Shu3",
    ["Kick Density 4"] = "Kick",
    ["Snare Density 4"] = "Snar",
    ["Closed Hat Density 4"] = "CHat",
    ["Open Hat Density 4"] = "OHat",
    ["Perc Density 4"] = "Perc",
    ["Clap Density 4"] = "Clap",
    ["Cymbal Density 4"] = "Cymb",
    ["Low Perc Density 4"] = "LPrc",
    ["Bars 4"] = "Bar4",
    ["Tempo 4"] = "Tmp4",
    ["Rotate 4"] = "Rot4",
    ["Spread 4"] = "Spr4",
    ["Shuffle 4"] = "Shu4",
    ["Kick Density 5"] = "Kick",
    ["Snare Density 5"] = "Snar",
    ["Closed Hat Density 5"] = "CHat",
    ["Open Hat Density 5"] = "OHat",
    ["Perc Density 5"] = "Perc",
    ["Clap Density 5"] = "Clap",
    ["Cymbal Density 5"] = "Cymb",
    ["Low Perc Density 5"] = "LPrc",
    ["Bars 5"] = "Bar5",
    ["Tempo 5"] = "Tmp5",
    ["Rotate 5"] = "Rot5",
    ["Spread 5"] = "Spr5",
    ["Shuffle 5"] = "Shu5",
    ["Kick Density 6"] = "Kick",
    ["Snare Density 6"] = "Snar",
    ["Closed Hat Density 6"] = "CHat",
    ["Open Hat Density 6"] = "OHat",
    ["Perc Density 6"] = "Perc",
    ["Clap Density 6"] = "Clap",
    ["Cymbal Density 6"] = "Cymb",
    ["Low Perc Density 6"] = "LPrc",
    ["Bars 6"] = "Bar6",
    ["Tempo 6"] = "Tmp6",
    ["Rotate 6"] = "Rot6",
    ["Spread 6"] = "Spr6",
    ["Shuffle 6"] = "Shu6",
    ["Kick Density 7"] = "Kick",
    ["Snare Density 7"] = "Snar",
    ["Closed Hat Density 7"] = "CHat",
    ["Open Hat Density 7"] = "OHat",
    ["Perc Density 7"] = "Perc",
    ["Clap Density 7"] = "Clap",
    ["Cymbal Density 7"] = "Cymb",
    ["Low Perc Density 7"] = "LPrc",
    ["Bars 7"] = "Bar7",
    ["Tempo 7"] = "Tmp7",
    ["Rotate 7"] = "Rot7",
    ["Spread 7"] = "Spr7",
    ["Shuffle 7"] = "Shu7",
    ["Kick Density 8"] = "Kick",
    ["Snare Density 8"] = "Snar",
    ["Closed Hat Density 8"] = "CHat",
    ["Open Hat Density 8"] = "OHat",
    ["Perc Density 8"] = "Perc",
    ["Clap Density 8"] = "Clap",
    ["Cymbal Density 8"] = "Cymb",
    ["Low Perc Density 8"] = "LPrc",
    ["Bars 8"] = "Bar8",
    ["Tempo 8"] = "Tmp8",
    ["Rotate 8"] = "Rot8",
    ["Spread 8"] = "Spr8",
    ["Shuffle 8"] = "Shu8",
  },
  ["Klang"] = {
    ["Instrument"] = "Inst",
    ["Master_Volume"] = "Vol",
    ["SampleStart"] = "Star",
    ["Octave"] = "Octa",
    ["Semitune"] = "Semi",
    ["Finetune"] = "Fine",
    ["Filter_Cutoff"] = "Cuto",
    ["Filter_Reso"] = "Reso",
    ["Filter_Env"] = "Env",
    ["Filter_Type"] = "Type",
    ["Filter_Velocity"] = "FVel",
    ["Filter_KeyFollow"] = "KeyF",
    ["Amp_Velocity"] = "AVel",
    ["Filter_Attack"] = "FAtt",
    ["Filter_Decay"] = "FDec",
    ["Filter_Sustain"] = "FSus",
    ["Filter_Release"] = "FRel",
    ["Amp_Attack"] = "Atta",
    ["Amp_Decay"] = "Deca",
    ["Amp_Sustain"] = "Sust",
    ["Amp_Release"] = "Rele",
    ["Mod Wheel to Sample Start"] = "Star",
    ["Mod Wheel to Filter Cutoff"] = "Cuto",
    ["Mod Wheel to Amp Level"] = "Amp",
    ["Pitch_Bend_Range"] = "Rang",
    ["Delay_Time"] = "DTim",
    ["Delay_Feedback"] = "Fdbk",
    ["Reverb_Time"] = "RTim",
    ["Reverb_PreDelay"] = "PreD",
    ["Synced_Delay_Time"] = "STim",
    ["Reverb_HighDamp"] = "High",
    ["Reverb_LowDamp"] = "LowD",
    ["Delay_Damp"] = "Damp",
    ["Delay Amount"] = "Dela",
    ["Reverb Amount"] = "Reve",
  },
  ["RandomTool"] = {
    ["Conditional Steps"] = "Step",
    ["Conditional Reset"] = "Rese",
    ["Probability"] = "Prob",
    ["Random Chance (Synced)"] = "(Syn",
    ["Random Pitch Mode"] = "Mode",
    ["Random Octaves"] = "Octa",
    ["Random Semitones"] = "Semi",
    ["Random Pitch Chance"] = "PCha",
    ["Random Velocity Mode"] = "Mode",
    ["Random Velocity Offset"] = "Offs",
    ["Random Velocity Chance"] = "VCha",
    ["Random Length Chance"] = "LCha",
    ["Pattern Select"] = "Ptn",
    ["Random Pitch Min"] = "Min",
    ["Random Pitch Max"] = "Max",
    ["Random Pitch Set To"] = "To",
    ["Random Velocity Min"] = "Min",
    ["Random Velocity Max"] = "Max",
    ["Random Velocity Set To"] = "To",
    ["Random Length Min"] = "Min",
    ["Random Length Max"] = "Max",
    ["Random Length Set To"] = "To",
  },
  ["ScalesChords"] = {
    ["Key"] = "Key",
    ["Scale"] = "Scal",
    ["Notes"] = "Note",
    ["Inversion"] = "Inve",
  },
  ["PolyStep"] = {
    ["Midi Transpose"] = "Trns",
    ["Pattern Select"] = "Ptn",
    ["P1 Key"] = "Key1",
    ["P1 Scale"] = "Sca1",
    ["P1 Auto Switch"] = "Swi1",
    ["P2 Key"] = "Key2",
    ["P2 Scale"] = "Sca2",
    ["P2 Auto Switch"] = "Swi2",
    ["P3 Key"] = "Key3",
    ["P3 Scale"] = "Sca3",
    ["P3 Auto Switch"] = "Swi3",
    ["P4 Key"] = "Key4",
    ["P4 Scale"] = "Sca4",
    ["P4 Auto Switch"] = "Swi4",
    ["P5 Key"] = "Key5",
    ["P5 Scale"] = "Sca5",
    ["P5 Auto Switch"] = "Swi5",
    ["P6 Key"] = "Key6",
    ["P6 Scale"] = "Sca6",
    ["P6 Auto Switch"] = "Swi6",
    ["P7 Key"] = "Key7",
    ["P7 Scale"] = "Sca7",
    ["P7 Auto Switch"] = "Swi7",
    ["P8 Key"] = "Key8",
    ["P8 Scale"] = "Sca8",
    ["P8 Auto Switch"] = "Swi8",
  },
  ["NoteEcho"] = {
    ["Step Length Free"] = "Free",
    ["Step Length Synced"] = "Sync",
    ["Velocity"] = "Vel",
    ["Pitch"] = "Pitc",
    ["Repeats"] = "Repe",
  },
  ["NoteTool"] = {
    ["Low Key"] = "LKey",
    ["High Key"] = "HKey",
    ["Low Velocity"] = "LVel",
    ["High Velocity"] = "HVel",
    ["Pitch Offset"] = "POff",
    ["Fixed Pitch"] = "Pitc",
    ["Octave Offset"] = "OOff",
    ["Velocity Offset"] = "VOff",
    ["Fixed Velocity"] = "FVel",
    ["Scale Velocity"] = "SVel",
    ["Velocity Adjust Mode"] = "VMod",
    ["Note Length"] = "Leng",
    ["Max Notes"] = "Note",
    ["Routing Mode"] = "RMod",
    ["Pattern Select"] = "Ptn",
    ["Velocity Curve P1 Y"] = "Y1",
    ["Velocity Curve P1 Shape"] = "Sha1",
    ["Velocity Curve P2 X"] = "X",
    ["Velocity Curve P2 Y"] = "Y2",
    ["Velocity Curve P2 Shape"] = "Sha2",
    ["Velocity Curve P3 Y"] = "Y3",
    ["Note Length Mode"] = "NMod",
    ["Restrict Poly Prio"] = "Prio",
    ["Hold Mode"] = "HMod",
  },
  ["Rytmik"] = {
    ["Delay_Time"] = "Time",
    ["Delay_Feedback"] = "Fdbk",
    ["Master_Delay"] = "Dela",
    ["Master_Pitch"] = "Pitc",
    ["Reverb_Decay"] = "RDec",
    ["Reverb_LoCut"] = "LoCu",
    ["Reverb_HiCut"] = "HiCu",
    ["Master_Reverb"] = "Reve",
    ["Compressor_Threshold"] = "Thre",
    ["Compressor_Ratio"] = "Rati",
    ["Master_Volume"] = "Vol",
    ["Master_Filter"] = "Filt",
    ["Master_Decay"] = "MDec",
    ["Master_Distortion"] = "Dist",
    ["Drum_1_Delay_Amount"] = "Del1",
    ["Drum_2_Delay_Amount"] = "Del2",
    ["Drum_3_Delay_Amount"] = "Del3",
    ["Drum_4_Delay_Amount"] = "Del4",
    ["Drum_1_Reverb_Amount"] = "Rev1",
    ["Drum_2_Reverb_Amount"] = "Rev2",
    ["Drum_3_Reverb_Amount"] = "Rev3",
    ["Drum_4_Reverb_Amount"] = "Rev4",
    ["Drum_1_Volume"] = "Vol1",
    ["Drum_2_Volume"] = "Vol2",
    ["Drum_3_Volume"] = "Vol3",
    ["Drum_4_Volume"] = "Vol4",
    ["Drum_1_Pan"] = "Pan1",
    ["Drum_2_Pan"] = "Pan2",
    ["Drum_3_Pan"] = "Pan3",
    ["Drum_4_Pan"] = "Pan4",
    ["Drum_5_Delay_Amount"] = "Del5",
    ["Drum_6_Delay_Amount"] = "Del6",
    ["Drum_7_Delay_Amount"] = "Del7",
    ["Drum_8_Delay_Amount"] = "Del8",
    ["Drum_5_Reverb_Amount"] = "Rev5",
    ["Drum_6_Reverb_Amount"] = "Rev6",
    ["Drum_7_Reverb_Amount"] = "Rev7",
    ["Drum_8_Reverb_Amount"] = "Rev8",
    ["Drum_5_Volume"] = "Vol5",
    ["Drum_6_Volume"] = "Vol6",
    ["Drum_7_Volume"] = "Vol7",
    ["Drum_8_Volume"] = "Vol8",
    ["Drum_5_Pan"] = "Pan5",
    ["Drum_6_Pan"] = "Pan6",
    ["Drum_7_Pan"] = "Pan7",
    ["Drum_8_Pan"] = "Pan8",
    ["Drum_1_Pitch"] = "Pit1",
    ["Drum_2_Pitch"] = "Pit2",
    ["Drum_3_Pitch"] = "Pit3",
    ["Drum_4_Pitch"] = "Pit4",
    ["Drum_1_End"] = "End1",
    ["Drum_2_End"] = "End2",
    ["Drum_3_End"] = "End3",
    ["Drum_4_End"] = "End4",
    ["Drum_1_Release"] = "Rel1",
    ["Drum_2_Release"] = "Rel2",
    ["Drum_3_Release"] = "Rel3",
    ["Drum_4_Release"] = "Rel4",
    ["Drum_1_Dist_Drive"] = "Dri1",
    ["Drum_2_Dist_Drive"] = "Dri2",
    ["Drum_3_Dist_Drive"] = "Dri3",
    ["Drum_4_Dist_Drive"] = "Dri4",
    ["Drum_5_Pitch"] = "Pit5",
    ["Drum_6_Pitch"] = "Pit6",
    ["Drum_7_Pitch"] = "Pit7",
    ["Drum_8_Pitch"] = "Pit8",
    ["Drum_5_End"] = "End5",
    ["Drum_6_End"] = "End6",
    ["Drum_7_End"] = "End7",
    ["Drum_8_End"] = "End8",
    ["Drum_5_Release"] = "Rel5",
    ["Drum_6_Release"] = "Rel6",
    ["Drum_7_Release"] = "Rel7",
    ["Drum_8_Release"] = "Rel8",
    ["Drum_5_Dist_Drive"] = "Dri5",
    ["Drum_6_Dist_Drive"] = "Dri6",
    ["Drum_7_Dist_Drive"] = "Dri7",
    ["Drum_8_Dist_Drive"] = "Dri8",
    ["Drum_1_Lo_Cut_Freq"] = "LCu1",
    ["Drum_2_Lo_Cut_Freq"] = "LCu2",
    ["Drum_3_Lo_Cut_Freq"] = "LCu3",
    ["Drum_4_Lo_Cut_Freq"] = "LCu4",
    ["Drum_1_Hi_Cut_Freq"] = "HCu1",
    ["Drum_2_Hi_Cut_Freq"] = "HCu2",
    ["Drum_3_Hi_Cut_Freq"] = "HCu3",
    ["Drum_4_Hi_Cut_Freq"] = "HCu4",
    ["Drum_5_Lo_Cut_Freq"] = "LCu5",
    ["Drum_6_Lo_Cut_Freq"] = "LCu6",
    ["Drum_7_Lo_Cut_Freq"] = "LCu7",
    ["Drum_8_Lo_Cut_Freq"] = "LCu8",
    ["Drum_5_Hi_Cut_Freq"] = "HCu5",
    ["Drum_6_Hi_Cut_Freq"] = "HCu6",
    ["Drum_7_Hi_Cut_Freq"] = "HCu7",
    ["Drum_8_Hi_Cut_Freq"] = "HCu8",
  },
  ["MIDIOut"] = {
    ["Pitch Bend"] = "Bend",
    ["Program Change"] = "PCha",
    ["MIDI Channel"] = "MCha",
    ["Aftertouch"] = "Afte",
    ["CV Scale 1"] = "Sca1",
    ["CC Assignment"] = "Assi",
    ["CV Scale 2"] = "Sca2",
    ["CC Assignment 2"] = "Ass2",
    ["CV Scale 3"] = "Sca3",
    ["CC Assignment 3"] = "Ass3",
    ["CV Scale 4"] = "Sca4",
    ["CC Assignment 4"] = "Ass4",
    ["CV Scale 5"] = "Sca5",
    ["CC Assignment 5"] = "Ass5",
    ["CV Scale 6"] = "Sca6",
    ["CC Assignment 6"] = "Ass6",
    ["CV Scale 7"] = "Sca7",
    ["CC Assignment 7"] = "Ass7",
    ["CV Scale 8"] = "Sca8",
    ["CC Assignment 8"] = "Ass8",
    ["CC 0"] = "CC0",
    ["CC 1"] = "CC1",
    ["CC 2"] = "CC2",
    ["CC 3"] = "CC3",
    ["CC 4"] = "CC4",
    ["CC 5"] = "CC5",
    ["CC 6"] = "CC6",
    ["CC 7"] = "CC7",
    ["CC 8"] = "CC8",
    ["CC 9"] = "CC9",
    ["CC 10"] = "CC10",
    ["CC 11"] = "CC11",
    ["CC 12"] = "CC12",
    ["CC 13"] = "CC13",
    ["CC 14"] = "CC14",
    ["CC 15"] = "CC15",
    ["CC 16"] = "CC16",
    ["CC 17"] = "CC17",
    ["CC 18"] = "CC18",
    ["CC 19"] = "CC19",
    ["CC 20"] = "CC20",
    ["CC 21"] = "CC21",
    ["CC 22"] = "CC22",
    ["CC 23"] = "CC23",
    ["CC 24"] = "CC24",
    ["CC 25"] = "CC25",
    ["CC 26"] = "CC26",
    ["CC 27"] = "CC27",
    ["CC 28"] = "CC28",
    ["CC 29"] = "CC29",
    ["CC 30"] = "CC30",
    ["CC 31"] = "CC31",
    ["CC 32"] = "CC32",
    ["CC 33"] = "CC33",
    ["CC 34"] = "CC34",
    ["CC 35"] = "CC35",
    ["CC 36"] = "CC36",
    ["CC 37"] = "CC37",
    ["CC 38"] = "CC38",
    ["CC 39"] = "CC39",
    ["CC 40"] = "CC40",
    ["CC 41"] = "CC41",
    ["CC 42"] = "CC42",
    ["CC 43"] = "CC43",
    ["CC 44"] = "CC44",
    ["CC 45"] = "CC45",
    ["CC 46"] = "CC46",
    ["CC 47"] = "CC47",
    ["CC 48"] = "CC48",
    ["CC 49"] = "CC49",
    ["CC 50"] = "CC50",
    ["CC 51"] = "CC51",
    ["CC 52"] = "CC52",
    ["CC 53"] = "CC53",
    ["CC 54"] = "CC54",
    ["CC 55"] = "CC55",
    ["CC 56"] = "CC56",
    ["CC 57"] = "CC57",
    ["CC 58"] = "CC58",
    ["CC 59"] = "CC59",
    ["CC 60"] = "CC60",
    ["CC 61"] = "CC61",
    ["CC 62"] = "CC62",
    ["CC 63"] = "CC63",
    ["CC 64"] = "CC64",
    ["CC 65"] = "CC65",
    ["CC 66"] = "CC66",
    ["CC 67"] = "CC67",
    ["CC 68"] = "CC68",
    ["CC 69"] = "CC69",
    ["CC 70"] = "CC70",
    ["CC 71"] = "CC71",
    ["CC 72"] = "CC72",
    ["CC 73"] = "CC73",
    ["CC 74"] = "CC74",
    ["CC 75"] = "CC75",
    ["CC 76"] = "CC76",
    ["CC 77"] = "CC77",
    ["CC 78"] = "CC78",
    ["CC 79"] = "CC79",
    ["CC 80"] = "CC80",
    ["CC 81"] = "CC81",
    ["CC 82"] = "CC82",
    ["CC 83"] = "CC83",
    ["CC 84"] = "CC84",
    ["CC 85"] = "CC85",
    ["CC 86"] = "CC86",
    ["CC 87"] = "CC87",
    ["CC 88"] = "CC88",
    ["CC 89"] = "CC89",
    ["CC 90"] = "CC90",
    ["CC 91"] = "CC91",
    ["CC 92"] = "CC92",
    ["CC 93"] = "CC93",
    ["CC 94"] = "CC94",
    ["CC 95"] = "CC95",
    ["CC 96"] = "CC96",
    ["CC 97"] = "CC97",
    ["CC 98"] = "CC98",
    ["CC 99"] = "CC99",
    ["CC 100"] = "C100",
    ["CC 101"] = "C101",
    ["CC 102"] = "C102",
    ["CC 103"] = "C103",
    ["CC 104"] = "C104",
    ["CC 105"] = "C105",
    ["CC 106"] = "C106",
    ["CC 107"] = "C107",
    ["CC 108"] = "C108",
    ["CC 109"] = "C109",
    ["CC 110"] = "C110",
    ["CC 111"] = "C111",
    ["CC 112"] = "C112",
    ["CC 113"] = "C113",
    ["CC 114"] = "C114",
    ["CC 115"] = "C115",
    ["CC 116"] = "C116",
    ["CC 117"] = "C117",
    ["CC 118"] = "C118",
    ["CC 119"] = "C119",
  },
  ["GainTool"] = {
    ["Input Mode"] = "IMod",
    ["Gain"] = "Gain",
    ["Main Mix Gain"] = "MMix",
    ["Aux Mix Gain"] = "AMix",
    ["Main X-Fade Gain"] = "MXFa",
    ["X-Fade"] = "Fade",
    ["Aux X-Fade Gain"] = "AXFa",
    ["Output Mode"] = "OMod",
    ["Width"] = "Widt",
    ["Pan"] = "Pan",
    ["Route"] = "Rout",
    ["Pan Left"] = "Left",
    ["Pan Right"] = "Righ",
  },
  ["Pulsar"] = {
    ["LFO1 Rate Free"] = "Free",
    ["LFO1 Waveform"] = "Wave",
    ["LFO1 Level"] = "Lvl1",
    ["LFO2 to LFO1 Rate"] = "ToRt",
    ["LFO1 Phase"] = "Phas",
    ["LFO1 Shuffle"] = "Shu1",
    ["LFO1 Lag"] = "Lag1",
    ["LFO2 to LFO1 Level"] = "ToLv",
    ["LFO2 Rate Free"] = "Free",
    ["LFO2 Waveform"] = "Wave",
    ["LFO2 Level"] = "Lvl2",
    ["LFO2 Phase"] = "Phas",
    ["LFO2 Shuffle"] = "Shu2",
    ["LFO2 Lag"] = "Lag2",
    ["Attack"] = "Atta",
    ["Release"] = "Rele",
    ["Keyboard Track"] = "Trac",
    ["LFO1 Env Rate"] = "Rat1",
    ["LFO1 Env Level"] = "Env1",
    ["LFO2 Env Rate"] = "Rat2",
    ["LFO2 Env Level"] = "Env2",
    ["LFO1 Rate Synced"] = "Syn1",
    ["LFO2 Rate Synced"] = "Syn2",
  },
  ["Mixer142"] = {
    ["Channel 1 Level"] = "Cha1",
    ["Channel 2 Level"] = "Cha2",
    ["Channel 3 Level"] = "Cha3",
    ["Channel 4 Level"] = "Cha4",
    ["Channel 5 Level"] = "Cha5",
    ["Channel 6 Level"] = "Cha6",
    ["Channel 7 Level"] = "Cha7",
    ["Channel 8 Level"] = "Cha8",
    ["Channel 9 Level"] = "Cha9",
    ["Channel 10 Level"] = "Ch10",
    ["Channel 11 Level"] = "Ch11",
    ["Channel 12 Level"] = "Ch12",
    ["Channel 13 Level"] = "Ch13",
    ["Channel 14 Level"] = "Ch14",
    ["Master Level"] = "Mast",
    ["Channel 1 Pan"] = "Pan1",
    ["Channel 2 Pan"] = "Pan2",
    ["Channel 3 Pan"] = "Pan3",
    ["Channel 4 Pan"] = "Pan4",
    ["Channel 5 Pan"] = "Pan5",
    ["Channel 6 Pan"] = "Pan6",
    ["Channel 7 Pan"] = "Pan7",
    ["Channel 8 Pan"] = "Pan8",
    ["Channel 9 Pan"] = "Pan9",
    ["Channel 10 Pan"] = "Pa10",
    ["Channel 11 Pan"] = "Pa11",
    ["Channel 12 Pan"] = "Pa12",
    ["Channel 13 Pan"] = "Pa13",
    ["Channel 14 Pan"] = "Pa14",
    ["Channel 1 Bass Amount"] = "Bas1",
    ["Channel 2 Bass Amount"] = "Bas2",
    ["Channel 3 Bass Amount"] = "Bas3",
    ["Channel 4 Bass Amount"] = "Bas4",
    ["Channel 5 Bass Amount"] = "Bas5",
    ["Channel 6 Bass Amount"] = "Bas6",
    ["Channel 7 Bass Amount"] = "Bas7",
    ["Channel 8 Bass Amount"] = "Bas8",
    ["Channel 9 Bass Amount"] = "Bas9",
    ["Channel 10 Bass Amount"] = "Ba10",
    ["Channel 11 Bass Amount"] = "Ba11",
    ["Channel 12 Bass Amount"] = "Ba12",
    ["Channel 13 Bass Amount"] = "Ba13",
    ["Channel 14 Bass Amount"] = "Ba14",
    ["Channel 1 Treble Amount"] = "Tre1",
    ["Channel 2 Treble Amount"] = "Tre2",
    ["Channel 3 Treble Amount"] = "Tre3",
    ["Channel 4 Treble Amount"] = "Tre4",
    ["Channel 5 Treble Amount"] = "Tre5",
    ["Channel 6 Treble Amount"] = "Tre6",
    ["Channel 7 Treble Amount"] = "Tre7",
    ["Channel 8 Treble Amount"] = "Tre8",
    ["Channel 9 Treble Amount"] = "Tre9",
    ["Channel 10 Treble Amount"] = "Tr10",
    ["Channel 11 Treble Amount"] = "Tr11",
    ["Channel 12 Treble Amount"] = "Tr12",
    ["Channel 13 Treble Amount"] = "Tr13",
    ["Channel 14 Treble Amount"] = "Tr14",
    ["Channel 1 Aux 1 Send"] = "Sen1",
    ["Channel 2 Aux 1 Send"] = "Sen2",
    ["Channel 3 Aux 1 Send"] = "Sen3",
    ["Channel 4 Aux 1 Send"] = "Sen4",
    ["Channel 5 Aux 1 Send"] = "Sen5",
    ["Channel 6 Aux 1 Send"] = "Sen6",
    ["Channel 7 Aux 1 Send"] = "Sen7",
    ["Channel 8 Aux 1 Send"] = "Sen8",
    ["Channel 9 Aux 1 Send"] = "Sen9",
    ["Channel 10 Aux 1 Send"] = "Se10",
    ["Channel 11 Aux 1 Send"] = "Se11",
    ["Channel 12 Aux 1 Send"] = "Se12",
    ["Channel 13 Aux 1 Send"] = "Se13",
    ["Channel 14 Aux 1 Send"] = "Se14",
    ["Aux 1 Return Level"] = "Retu",
    ["Channel 1 Aux 2 Send"] = "Sen1",
    ["Channel 2 Aux 2 Send"] = "Sen2",
    ["Channel 3 Aux 2 Send"] = "Sen3",
    ["Channel 4 Aux 2 Send"] = "Sen4",
    ["Channel 5 Aux 2 Send"] = "Sen5",
    ["Channel 6 Aux 2 Send"] = "Sen6",
    ["Channel 7 Aux 2 Send"] = "Sen7",
    ["Channel 8 Aux 2 Send"] = "Sen8",
    ["Channel 9 Aux 2 Send"] = "Sen9",
    ["Channel 10 Aux 2 Send"] = "Se10",
    ["Channel 11 Aux 2 Send"] = "Se11",
    ["Channel 12 Aux 2 Send"] = "Se12",
    ["Channel 13 Aux 2 Send"] = "Se13",
    ["Channel 14 Aux 2 Send"] = "Se14",
    ["Aux 2 Return Level"] = "Retu",
    ["Channel 1 Aux 3 Send"] = "Sen1",
    ["Channel 2 Aux 3 Send"] = "Sen2",
    ["Channel 3 Aux 3 Send"] = "Sen3",
    ["Channel 4 Aux 3 Send"] = "Sen4",
    ["Channel 5 Aux 3 Send"] = "Sen5",
    ["Channel 6 Aux 3 Send"] = "Sen6",
    ["Channel 7 Aux 3 Send"] = "Sen7",
    ["Channel 8 Aux 3 Send"] = "Sen8",
    ["Channel 9 Aux 3 Send"] = "Sen9",
    ["Channel 10 Aux 3 Send"] = "Se10",
    ["Channel 11 Aux 3 Send"] = "Se11",
    ["Channel 12 Aux 3 Send"] = "Se12",
    ["Channel 13 Aux 3 Send"] = "Se13",
    ["Channel 14 Aux 3 Send"] = "Se14",
    ["Aux 3 Return Level"] = "Retu",
    ["Channel 1 Aux 4 Send"] = "Sen1",
    ["Channel 2 Aux 4 Send"] = "Sen2",
    ["Channel 3 Aux 4 Send"] = "Sen3",
    ["Channel 4 Aux 4 Send"] = "Sen4",
    ["Channel 5 Aux 4 Send"] = "Sen5",
    ["Channel 6 Aux 4 Send"] = "Sen6",
    ["Channel 7 Aux 4 Send"] = "Sen7",
    ["Channel 8 Aux 4 Send"] = "Sen8",
    ["Channel 9 Aux 4 Send"] = "Sen9",
    ["Channel 10 Aux 4 Send"] = "Se10",
    ["Channel 11 Aux 4 Send"] = "Se11",
    ["Channel 12 Aux 4 Send"] = "Se12",
    ["Channel 13 Aux 4 Send"] = "Se13",
    ["Channel 14 Aux 4 Send"] = "Se14",
    ["Aux 4 Return Level"] = "Retu",
  },
  ["RV7000"] = {
    ["Decay"] = "Deca",
    ["HF Damp"] = "Damp",
    ["Hi EQ"] = "EQ",
    ["Dry/Wet"] = "Wet",
    ["Soft Knob 1"] = "Kno1",
    ["Soft Knob 2"] = "Kno2",
    ["Soft Knob 3"] = "Kno3",
    ["Soft Knob 4"] = "Kno4",
    ["Soft Knob 5"] = "Kno5",
    ["Soft Knob 6"] = "Kno6",
    ["Soft Knob 7"] = "Kno7",
    ["Soft Knob 8"] = "Kno8",
    ["Edit Mode"] = "Mode",
  },
  ["Scream4"] = {
    ["Damage Control"] = "Cont",
    ["Damage Type"] = "DTyp",
    ["Parameter 1"] = "Par1",
    ["Parameter 2"] = "Par2",
    ["Cut Lo"] = "Lo",
    ["Cut Mid"] = "Mid",
    ["Cut Hi"] = "Hi",
    ["Body Resonance"] = "Reso",
    ["Body Scale"] = "Scal",
    ["Body Auto"] = "Auto",
    ["Body Type"] = "BTyp",
    ["Master Level"] = "Mast",
  },
  ["Echo"] = {
    ["Delay Time"] = "Time",
    ["Right Ch Time Offset"] = "TOff",
    ["Feedback"] = "Fdbk",
    ["Right Ch Feedback Offset"] = "FOff",
    ["Ping-Pong Pan"] = "Pan",
    ["Diffuse Spread"] = "Sprd",
    ["Diffuse Amount"] = "Diff",
    ["Input Mode"] = "Mode",
    ["Dry/Wet Balance"] = "Wet",
    ["Roll Enabled"] = "Roll",
    ["Ducking"] = "Duck",
    ["Drive Amount"] = "Driv",
    ["Drive Type"] = "Type",
    ["Envelope"] = "Enve",
    ["Wobble"] = "Wobb",
    ["Filter Frequency"] = "Freq",
    ["Filter Resonance"] = "Reso",
    ["LFO Rate"] = "Rate",
    ["LFO Amount"] = "LFO",
  },
  ["Pulveriser"] = {
    ["Squash"] = "Squa",
    ["Dirt"] = "Dirt",
    ["Filter Mode"] = "Mode",
    ["Release"] = "Rele",
    ["Tone"] = "Tone",
    ["Filter Frequency"] = "Freq",
    ["Peak"] = "Peak",
    ["Volume"] = "Vol",
    ["Blend"] = "Blen",
    ["Tremor to Frequency"] = "TrFr",
    ["Tremor Rate"] = "Rate",
    ["Tremor Waveform"] = "Wave",
    ["Tremor Lag"] = "Lag",
    ["Follower to Rate"] = "FoRa",
    ["Tremor to Volume"] = "TrVo",
    ["Follower to Frequency"] = "FoFr",
    ["Follower Threshold"] = "Thre",
    ["Follower Attack"] = "Atta",
    ["Follower Release"] = "Rele",
  },
  ["BV512"] = {
    ["Band Count"] = "Coun",
    ["Attack"] = "Atta",
    ["Decay"] = "Deca",
    ["Shift"] = "Shif",
    ["HF Emphasis"] = "Emph",
    ["Dry/Wet"] = "Wet",
    ["Band Level 1"] = "Ban1",
    ["Band Level 2"] = "Ban2",
    ["Band Level 3"] = "Ban3",
    ["Band Level 4"] = "Ban4",
    ["Band Level 5"] = "Ban5",
    ["Band Level 6"] = "Ban6",
    ["Band Level 7"] = "Ban7",
    ["Band Level 8"] = "Ban8",
    ["Band Level 9"] = "Ban9",
    ["Band Level 10"] = "Ba10",
    ["Band Level 11"] = "Ba11",
    ["Band Level 12"] = "Ba12",
    ["Band Level 13"] = "Ba13",
    ["Band Level 14"] = "Ba14",
    ["Band Level 15"] = "Ba15",
    ["Band Level 16"] = "Ba16",
    ["Band Level 17"] = "Ba17",
    ["Band Level 18"] = "Ba18",
    ["Band Level 19"] = "Ba19",
    ["Band Level 20"] = "Ba20",
    ["Band Level 21"] = "Ba21",
    ["Band Level 22"] = "Ba22",
    ["Band Level 23"] = "Ba23",
    ["Band Level 24"] = "Ba24",
    ["Band Level 25"] = "Ba25",
    ["Band Level 26"] = "Ba26",
    ["Band Level 27"] = "Ba27",
    ["Band Level 28"] = "Ba28",
    ["Band Level 29"] = "Ba29",
    ["Band Level 30"] = "Ba30",
    ["Band Level 31"] = "Ba31",
    ["Band Level 32"] = "Ba32",
  },
  ["Neptune"] = {
    ["Pitch Bend Range"] = "Rang",
    ["Vibrato Rate"] = "Rate",
    ["Scale Memory"] = "Memo",
    ["Semitones"] = "Semi",
    ["Mod Wheel"] = "Whee",
    ["Catch Zone"] = "Zone",
    ["Cent"] = "Cent",
    ["Correction Speed"] = "Spee",
    ["Preserve Expression"] = "Expr",
    ["Formant Shift"] = "Shif",
    ["Pitched Signal Level"] = "Sign",
    ["Voice Synth Level"] = "Synt",
  },
  ["MClassEQ"] = {
    ["Low Shelf Frequency"] = "LoFr",
    ["Parametric 1 Frequency"] = "P1Fr",
    ["Parametric 2 Frequency"] = "P2Fr",
    ["Hi Shelf Frequency"] = "HiFr",
    ["Low Shelf Gain"] = "LoGa",
    ["Parametric 1 Gain"] = "P1Ga",
    ["Parametric 2 Gain"] = "P2Ga",
    ["Hi Shelf Gain"] = "HiGa",
    ["Low Shelf Q"] = "LoQ",
    ["Parametric 1 Q"] = "P1Q",
    ["Parametric 2 Q"] = "P2Q",
    ["Hi Shelf Q"] = "HiQ",
  },
  ["MClassImg"] = {
    ["Low Width"] = "LWid",
    ["X-Over Frequency"] = "Freq",
    ["High Width"] = "HWid",
    ["Solo Mode"] = "Mode",
  },
  ["MClassComp"] = {
    ["Input Gain"] = "IGai",
    ["Threshold"] = "Thre",
    ["Ratio"] = "Rati",
    ["Attack"] = "Atta",
    ["Release"] = "Rele",
    ["Output Gain"] = "OGai",
  },
  ["MClassMax"] = {
    ["Input Gain"] = "IGai",
    ["Attack Speed"] = "ASpe",
    ["Release Speed"] = "RSpe",
    ["Output Gain"] = "OGai",
    ["Soft Clip Amount"] = "Clip",
  },
  ["RV7"] = {
    ["Algorithm"] = "Algo",
    ["Size"] = "Size",
    ["Decay"] = "Deca",
    ["Damping"] = "Damp",
    ["Dry/Wet"] = "Wet",
  },
  ["DDL1"] = {
    ["DelayTime (steps)"] = "Step",
    ["DelayTime (ms)"] = "ms",
    ["Feedback"] = "Fdbk",
    ["Pan"] = "Pan",
    ["Dry/Wet Balance"] = "Bala",
  },
  ["D11"] = {
    ["Amount"] = "Amou",
    ["Foldback"] = "Fold",
  },
  ["ECF42"] = {
    ["Frequency"] = "Freq",
    ["Resonance"] = "Reso",
    ["Env Amount"] = "Env",
    ["Velocity"] = "Vel",
    ["Attack"] = "Atta",
    ["Decay"] = "Deca",
    ["Sustain"] = "Sust",
    ["Release"] = "Rele",
    ["Mode"] = "Mode",
  },
  ["CF101"] = {
    ["Delay"] = "Dela",
    ["Feedback"] = "Fdbk",
    ["Rate"] = "Rate",
    ["Modulation Amount"] = "Modu",
  },
  ["PH90"] = {
    ["Frequency"] = "Freq",
    ["Split"] = "Spli",
    ["Width"] = "Widt",
    ["Rate"] = "Rate",
    ["Frequency Modulation"] = "Modu",
    ["Feedback"] = "Fdbk",
  },
  ["UN16"] = {
    ["Voice Count"] = "Coun",
    ["Detune"] = "Detu",
    ["Dry/Wet"] = "Wet",
  },
  ["COMP01"] = {
    ["Ratio"] = "Rati",
    ["Threshold"] = "Thre",
    ["Attack"] = "Atta",
    ["Release"] = "Rele",
  },
  ["PEQ2"] = {
    ["Filter A Freq"] = "Freq",
    ["Filter A Q"] = "Q",
    ["Filter A Gain"] = "Gain",
    ["Filter B Freq"] = "Freq",
    ["Filter B Q"] = "Q",
    ["Filter B Gain"] = "Gain",
  },
  ["Audiomatic"] = {
    ["Input Gain"] = "Gain",
    ["Preset"] = "Pres",
    ["Transform"] = "Tran",
    ["Dry Wet"] = "Wet",
    ["Volume"] = "Vol",
  },
  ["ChanDyn"] = {
    ["Input Gain"] = "Gain",
    ["Comp Ratio"] = "Rati",
    ["Comp Threshold"] = "CThr",
    ["Comp Release"] = "CRel",
    ["Gate Hold"] = "Hold",
    ["Gate Range"] = "Rang",
    ["Gate Threshold"] = "GThr",
    ["Gate Release"] = "GRel",
    ["Mix"] = "Mix",
  },
  ["ChanEQ"] = {
    ["LF Gain"] = "LFGa",
    ["LMF Gain"] = "LMGa",
    ["HMF Gain"] = "HMGa",
    ["HF Gain"] = "HFGa",
    ["LF Frequency"] = "LFFr",
    ["LMF Frequency"] = "LMFr",
    ["HMF Frequency"] = "HMFr",
    ["HF Frequency"] = "HFFr",
    ["HPF Frequency"] = "HPFr",
    ["LMF Q"] = "LQ",
    ["HMF Q"] = "HQ",
    ["LPF Frequency"] = "LPFr",
    ["Gain"] = "Gain",
  },
  ["MasterComp"] = {
    ["Threshold"] = "Thre",
    ["Attack"] = "Atta",
    ["Input Gain"] = "IGai",
    ["Ratio"] = "Rati",
    ["Release"] = "Rele",
    ["Make-Up Gain"] = "MGai",
    ["Mix"] = "Mix",
  },
  ["Quartet"] = {
    ["Chorus Delay"] = "Dela",
    ["Chorus Depth"] = "CDep",
    ["Chorus Rate"] = "Rate",
    ["Chorus Feedback"] = "Fdbk",
    ["Chorus Width"] = "CWid",
    ["Chorus DryWet"] = "DryW",
    ["Stereo Mode"] = "Mode",
    ["Effect Select"] = "Effe",
    ["BBD Delay"] = "Dela",
    ["BBD Depth"] = "BDep",
    ["BBD Rate"] = "Rate",
    ["BBD Noise"] = "Nois",
    ["BBD Width"] = "BWid",
    ["BBD DryWet"] = "DryW",
    ["FFT Size"] = "FSiz",
    ["FFT Depth"] = "FDep",
    ["FFT Start"] = "Star",
    ["FFT End"] = "End",
    ["FFT Width"] = "FWid",
    ["FFT DryWet"] = "FDry",
    ["Grain Phase"] = "Phas",
    ["Grain Size"] = "GSiz",
    ["Grain Depth"] = "GDep",
    ["Grain Jitter"] = "Jitt",
    ["Grain Density"] = "Dens",
    ["Grain Width"] = "GWid",
    ["Grain DryWet"] = "GDry",
  },
  ["Sweeper"] = {
    ["Filter Drive"] = "Driv",
    ["Freq"] = "Freq",
    ["Reso"] = "Reso",
    ["Filter Type"] = "FTyp",
    ["Bandwidth"] = "Band",
    ["Phaser Stages"] = "Stag",
    ["Polarity"] = "Pola",
    ["Spread"] = "Sprd",
    ["Feedback"] = "Fdbk",
    ["DryWet"] = "DryW",
    ["Type"] = "Type",
    ["Stereo Mode"] = "Mode",
    ["Volume"] = "Vol",
    ["LFO Freq Mod"] = "LFFr",
    ["Env Freq Mod"] = "MoFr",
    ["LFO Amp Mod"] = "LFVo",
    ["Env Amp Mod"] = "MoVo",
    ["LFO Wave"] = "Wave",
    ["LFO Rate"] = "LRat",
    ["LFO Synced Rate"] = "LSyn",
    ["Rate Mod"] = "RMod",
    ["ModType"] = "ModT",
    ["Env Rate"] = "ERat",
    ["Env Synced Rate"] = "ESyn",
    ["Trig Thres"] = "Thre",
    ["Follow Gain"] = "Gain",
    ["Follow Attack"] = "Atta",
    ["Follow Release"] = "Rele",
  },
  ["Synchronous"] = {
    ["Dist Amount"] = "Dist",
    ["Dist Character"] = "Char",
    ["Filter Freq"] = "Freq",
    ["Filter Reso"] = "Reso",
    ["Dist Type"] = "DTyp",
    ["Filter Type"] = "FTyp",
    ["Filter Lag"] = "Lag",
    ["DryWet"] = "DryW",
    ["Level"] = "Leve",
    ["Master Level"] = "Mast",
    ["Delay  Amount"] = "Dela",
    ["Delay Time"] = "Time",
    ["Delay Feedback"] = "Fdbk",
    ["Delay Synched Time"] = "Sync",
    ["Delay Pan"] = "Pan",
    ["Reverb Amount"] = "Reve",
    ["Reverb Decay"] = "Deca",
    ["Reverb Size"] = "Size",
    ["Reverb Damp"] = "Damp",
  },
  ["GuitarAmp"] = {
    ["Amp Switch"] = "ASwi",
    ["Cab Switch"] = "CSwi",
    ["Gate"] = "Gate",
    ["Gain"] = "Gain",
    ["Bass"] = "Bass",
    ["Mid"] = "Mid",
    ["Treble"] = "Treb",
    ["Poweramp Gain"] = "PGai",
    ["Volume"] = "Vol",
  },
  ["BassAmp"] = {
    ["Amp Switch"] = "ASwi",
    ["Cab Switch"] = "CSwi",
    ["Drive"] = "Driv",
    ["Bass"] = "Bass",
    ["Middle"] = "Midd",
    ["Mid Freq"] = "Freq",
    ["Treble"] = "Treb",
    ["Volume"] = "Vol",
  },
  ["StereoTool"] = {
    ["Widening"] = "Wide",
    ["Low Bypass"] = "Bypa",
    ["Frequency"] = "Freq",
  },
  ["RPG8"] = {
    ["Velocity/Manual"] = "Velo",
    ["Mode"] = "Mode",
    ["Octave"] = "Octa",
    ["Insert"] = "Inse",
    ["Octave Shift"] = "Shif",
    ["Rate"] = "Rate",
    ["Gate Length"] = "Gate",
    ["Pattern Step Count"] = "Step",
  },
  ["LineMixer"] = {
    ["Channel 1 Level"] = "Cha1",
    ["Channel 2 Level"] = "Cha2",
    ["Channel 3 Level"] = "Cha3",
    ["Channel 4 Level"] = "Cha4",
    ["Channel 5 Level"] = "Cha5",
    ["Channel 6 Level"] = "Cha6",
    ["Aux Return Level"] = "Retu",
    ["Master Level"] = "Mast",
    ["Channel 1 Pan"] = "Pan1",
    ["Channel 2 Pan"] = "Pan2",
    ["Channel 3 Pan"] = "Pan3",
    ["Channel 4 Pan"] = "Pan4",
    ["Channel 5 Pan"] = "Pan5",
    ["Channel 6 Pan"] = "Pan6",
    ["Channel 1 Aux Send"] = "Sen1",
    ["Channel 2 Aux Send"] = "Sen2",
    ["Channel 3 Aux Send"] = "Sen3",
    ["Channel 4 Aux Send"] = "Sen4",
    ["Channel 5 Aux Send"] = "Sen5",
    ["Channel 6 Aux Send"] = "Sen6",
  },
  ["Master"] = {
    ["Threshold"] = "Thre",
    ["Ratio"] = "Rati",
    ["Attack"] = "Atta",
    ["Release"] = "Rele",
    ["Make-Up Gain"] = "Gain",
    ["Rotary 1"] = "Rot1",
    ["Rotary 2"] = "Rot2",
    ["Rotary 3"] = "Rot3",
    ["Rotary 4"] = "Rot4",
    ["Master Level"] = "Mast",
    ["Ctrl Room Source"] = "Sour",
    ["Ctrl Room FX Select"] = "FX",
    ["Ctrl Room Level"] = "Room",
    ["FX1 Send Level"] = "Sen1",
    ["FX2 Send Level"] = "Sen2",
    ["FX3 Send Level"] = "Sen3",
    ["FX4 Send Level"] = "Sen4",
    ["FX5 Send Level"] = "Sen5",
    ["FX6 Send Level"] = "Sen6",
    ["FX7 Send Level"] = "Sen7",
    ["FX8 Send Level"] = "Sen8",
    ["FX1 Return Level"] = "Ret1",
    ["FX2 Return Level"] = "Ret2",
    ["FX3 Return Level"] = "Ret3",
    ["FX4 Return Level"] = "Ret4",
    ["FX5 Return Level"] = "Ret5",
    ["FX6 Return Level"] = "Ret6",
    ["FX7 Return Level"] = "Ret7",
    ["FX8 Return Level"] = "Ret8",
    ["FX1 Pan"] = "Pan1",
    ["FX2 Pan"] = "Pan2",
    ["FX3 Pan"] = "Pan3",
    ["FX4 Pan"] = "Pan4",
    ["FX5 Pan"] = "Pan5",
    ["FX6 Pan"] = "Pan6",
    ["FX7 Pan"] = "Pan7",
    ["FX8 Pan"] = "Pan8",
  },
  ["Song"] = {
    ["Play"] = "Play",
    ["New Alternative Take"] = "Alt",
    ["Record"] = "Rec",
    ["Loop On/Off"] = "Loop",
    ["Rewind"] = "Rew",
    ["Fast Forward"] = "FFwd",
    ["Undo"] = "Undo",
    ["Redo"] = "Redo",
    ["Tempo BPM"] = "BPM",
    ["Target Track (Delta)"] = "Trk",
    ["Left Loop Beat"] = "LBt",
    ["Right Loop Beat"] = "RBt",
    ["Bar Position"] = "Bar",
    ["Select Patch for Target Device (Delta)"] = "Ptch",
    ["Click On/Off"] = "Clik",
    ["Goto Left Locator"] = "LLoc",
    ["Goto Right Locator"] = "RLoc",
    ["New Overdub"] = "Ovdb",
    ["Auto-quantize"] = "AQnt",
    ["Reset Automation Override"] = "Rset",
    ["Target Track Mute"] = "Mute",
    ["Target Track Solo"] = "Solo",
    ["Left Loop Bar"] = "LBar",
    ["Right Loop Bar"] = "RBar",
    ["Click Level"] = "CVol",
    ["Pre Count Bars"] = "PreB",
    ["Tempo Decimal"] = "Dec",
    ["Beat Position"] = "Beat",
    ["Precount On/Off"] = "Pre",
    ["Stop"] = "Stop",
  },
}
-- @@labels end
