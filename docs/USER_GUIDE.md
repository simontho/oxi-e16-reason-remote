# OXI E16 Remote: user guide

This guide explains what the OXI E16 Remote surface does in Reason, how to read the E16's screen and rings while it runs, the Song page, how to customise the map, and what to do when something goes wrong. Installation is in the [README](../README.md#install).

## Contents

- [How it works](#how-it-works)
- [The screen](#the-screen)
- [The rings](#the-rings)
- [Knobs and pushes](#knobs-and-pushes)
- [Pages and Shift](#pages-and-shift)
- [Browsing patches](#browsing-patches)
- [The Song page](#the-song-page)
- [Devices](#devices)
- [Customising](#customising)
- [Troubleshooting](#troubleshooting)

## How it works

The E16 has a **Remote mode** in which a computer takes over its screen and knob rings over MIDI. This surface is a Reason Remote codec that uses it: Reason tells the codec which device has focus and every parameter's name and value, and the codec draws the E16's screen and lights its rings to match. Nothing runs on the E16 itself; you don't load a scene or script.

Reason gives a device the E16's focus when you **click the device** in the rack or **select its track** in the sequencer. The E16 follows whatever has focus. Reason's surface locking (Options → Surface Locking…) keeps the E16 on one device while you work elsewhere.

While the surface is active, the E16's own scenes and scripts don't run. See [Leaving Remote mode](#leaving-remote-mode).

## The screen

```
┌──────────────────────────────┐
│ SubTract Main 1              │  header: device, page name, page number
├──────────────────────────────┤
│ Atta │ ADec │ Sust │ Rele │  knobs 1–4
│ Freq │ Reso │ Env  │ FDec │  knobs 5–8
│ Rate │ LFO1 │ Mix  │ Tune │  knobs 9–12
│ Mast │ Port │      │Patch │  knobs 13–16
└──────────────────────────────┘
```

- **Header:** the device's name as Reason shows it in the rack (a device you rename shows its new name), the page name and its number.
- **Cells:** one per knob, laid out like the knobs. Each shows a 4-character label for the knob's parameter, usually the first four letters of its key word: `Freq` for Filter Freq, `Sust` for Amp Env Sustain. Where two knobs on a page would read the same, the label takes a letter or number from what tells them apart: `ADec` (Amp Env Decay) beside `FDec` (Filter Env Decay), `M2D1` for Mod 2's first destination. An empty cell is an unused knob.
- **The highlighted cell** (black on white) is the last knob you turned or pushed. Turn two knobs at once and both stay highlighted.
- **The value:** for one second after you turn a knob or press a push, the header shows the parameter's short name and its value (`ON` / `OFF` for a push). The labels stay put, so two envelopes' `Sust` knobs are told apart by their row and by the header as you turn them.

## The rings

Each knob's ring shows the parameter's value, in a colour that tells you what kind of parameter it is:

| Colour | Function | Examples |
|---|---|---|
| Rose | Envelope | Attack, Decay, Sustain, Release |
| Blue | Filter | Freq, Resonance, Filter Env Amount |
| Green | Pitch | Octave, Semi, Tune, Portamento |
| Cyan | Tone | Wave, Shape, Timbre, Drive |
| Purple | Modulation | LFO Rate, Mod Amount, matrix sources |
| White | Level | Volume, Gain, Pan, Mix |
| Orange | Effects | Delay, Reverb, Chorus |
| Pink | Sequence | Steps, Patterns, Gate, Swing |

Knob 16 (the patch knob) lights in the device's own colour. A parameter that doesn't fit any group shows the device colour, dimmed. Parameters that go from negative to positive (pan, bipolar amounts, fine tune) draw their ring from the centre.

The rings are kept deliberately dim so the colours stay distinct in a dark room. To make them brighter, see [Ring brightness](#ring-brightness).

## Knobs and pushes

- **Knobs** turn the parameter on their cell. They are endless and accelerate when turned fast.
- **Pushes** are the switches on each page: the push under a knob toggles or triggers the switch mapped there for that page (for example Filter On under a filter knob, a section's On under its first knob, or Pattern 1–8 on a sequencer's pattern page). A push's state shows in the header (`ON` / `OFF`) as you press it. See [DEVICES.md](DEVICES.md) for what each push does.

## Pages and Shift

Most devices have several pages (up to 12). Hold **Shift** to see them:

- Knobs 1–n show the page names. The current one is highlighted and its ring is full; the other pages' rings show in the colour of that page's main function, dimmed.
- The header shows `PG 3/8` (page 3 of 8).
- **Shift + push 1–12** goes to that page.
- **Shift + push 15** brings up the [Song page](#the-song-page) (shown as `Song` on knob 15).
- **Shift + push 16** (`EXIT`) leaves Remote mode. See below.

The E16 remembers the page while you change patches on the same device, and goes back to page 1 when you select a different device.

### Leaving Remote mode

The E16 can't leave Remote mode on its own. To use your E16 scenes again:

- **Shift + push 16:** back to the E16's scenes until Reason gives another device focus, which brings Remote mode back.
- To stop it for the session, untick **Use with Reason** for OXI E16 Remote in Preferences → Control Surfaces, or quit Reason.
- If the E16 stays in Remote mode after that (no scenes, no response to the OXI App), power-cycle it.

## Browsing patches

On page 1 of most instruments, **knob 16** is the patch knob (`Patch`). Each detent loads the next or previous patch, one at a time however fast you turn, and the header shows the patch's name. A few devices (Kong, EDS06s, the Combinator) use page 1 for their own controls instead.

## The Song page

The Song page controls Reason's transport and song. It shows on its own when no device has focus, or when the focused device isn't one the map knows. **Shift + push 15** brings it up over any device; press it again (or select another device) to go back.

The Song page keeps its rings dark until you use something, so a lit ring always means something: **Play** is green while the song plays, **Record** red while recording, and switches like Loop and Click white while on. A knob's ring lights white while you turn it.

### Page 1, Main

| | Knob | Push |
|---|---|---|
| 1 | | **Play / Stop** (starts the song; press again to stop) |
| 2 | | |
| 3 | | Record |
| 4 | | Loop on / off |
| 5 | | Rewind |
| 6 | | Fast forward |
| 7 | | Go to left locator |
| 8 | | Go to right locator |
| 9 | Tempo (BPM) | Tap tempo |
| 10 | Tempo (decimal) | |
| 11 | Click level | |
| 12 | Pre-count bars | |
| 13 | Bar position | Return to zero |
| 14 | Beat position | |
| 15 | | Click on / off |
| 16 | | Pre-count on / off |

### Page 2, Edit

| | Knob | Push |
|---|---|---|
| 1 | | Undo |
| 2 | | Redo |
| 3 | | New overdub |
| 4 | | New alternative take |
| 5 | | Auto-quantize |
| 6 | | Reset automation override |
| 7 | | Mute the selected track |
| 8 | | Solo the selected track |
| 9 | Left loop bar | Move loop left |
| 10 | Right loop bar | Move loop right |
| 11 | Left loop beat | |
| 12 | Right loop beat | |
| 13 | Select track | |
| 14 | Select patch for the selected track's device | |

## Devices

34 devices are mapped. [DEVICES.md](DEVICES.md) shows every page of every device, knob by knob and push by push.

| Group | Devices |
|---|---|
| Synths | SubTractor, Thor, Europa, Malström, Monotone, Polytone, Grain, Objekt, ID8 |
| Samplers and loops | NN-XT, NN-19, Mimic, Dr. Octo Rex |
| Drums | Kong, Redrum, BeatMap, EDS06s Drum Synth* |
| Players and sequencers | Matrix, Bassline Generator, Chord Sequencer, Dual Arpeggio, Drum Sequencer, Euclidean Rhythms*, Multiplex*, Screenprint* |
| Effects and utilities | Alligator, Ripley, Sidechain Tool, Ring5*, Bead5*, BI*, Macro* |
| Mixer and containers | Mixer channel strip, Combinator |

\* Rack Extensions. If you don't own one, its map is simply never used.

Notes:

- **Mixer channel strip:** the E16 follows the strip when you select the channel's track in the sequencer (if the channel has no track, right-click its Mix Channel device in the rack and choose Create Track). Clicking the strip in the Main Mixer doesn't move the E16. On page 1, knobs 5–8 and pushes 5–8 are meant for the insert FX's controls, but Reason currently leaves them blank.
- **Combinator:** page 1 is the Combinator's own knobs and buttons.
- **Kong:** its pages are per function (level, decay, tone, pitch…), with each pad's switches on the pushes.

## Customising

The files are plain text. Make a backup first, and after any change **remove the surface, quit Reason, copy the files and add the surface again**.

### Changing what a knob does

Open `OXI_E16_Remote.remotemap` in a text editor that keeps tab characters (the columns must be separated by real tabs). Each device is a `Scope` block; each line maps a control to a parameter:

```
Map	Rotary 5		Filter Freq
Map	Button 3		Osc2 On/Off
```

- **Knob** *k* on page *p* is `Rotary` 16 × (p − 1) + k. Page 1 is Rotary 1–16, page 2 is 17–32, and so on.
- **Push** *k* uses the page's push bank *b*: `Button` 16 × (b − 1) + k. A device's banks are the second string in its row of `SCOPES` in `OXI_E16_Remote.lua` (one character per page: `0` = no pushes, `1`–`9`, then `A`–`C` for banks 10–12).
- The parameter names must be exactly Reason's names. Reason's Remote Info documentation lists every device's remotable items.

### Page names and colours

Each device's row in `SCOPES` (in `OXI_E16_Remote.lua`) holds its page names (up to 4 characters each, separated by spaces), its push banks and its colour. The number of page names must match the pages the map uses.

### Ring brightness

`RING_TOP` near the top of `OXI_E16_Remote.lua` sets how bright the rings are (default 5; OXI's own colours go up to about 22). Higher is brighter; below 5 the colours start to look alike.

### Adding a device

A new device needs a scope in the map and an entry in the codec (a new name at the end of `DEVICE_MODES`, a row in `SCOPES`, and a `Map	Device		<parameter>		<name>` line in the scope). Look at an existing device beyond the first 16 (Grain, for example) and copy its pattern.

## Troubleshooting

| Problem | What to do |
|---|---|
| "OXI E16 Remote" isn't in the list when adding a surface | Check the codec files are in `Codecs/Lua Codecs/OXI Instruments/`, not `Maps/`, and that you restarted Reason. |
| Reason shows a codec error | The `.lua` file was changed or damaged; copy a fresh one from the release. |
| The E16 shows nothing, or its scenes keep running | Check MIDI Input = OXI E16 Port 1, Output = OXI E16 Port 2, "Use with Reason" ticked, and that no other surface uses Port 1. |
| A "Remote mode override" message instead of labels | You entered Remote mode while an E16 scene was playing. Select another device in Reason; the screen redraws. |
| Labels or pages look wrong after an update | Remove the surface, quit Reason, then add it again. Reason caches a surface's controls. |
| The E16 doesn't follow the mixer channel | Select the channel's sequencer track (see [Devices](#devices)). |
| The E16 is stuck in Remote mode, or OXI App uploads fail | Turn the surface off in Reason, then power-cycle the E16. |
| A device isn't followed | It isn't mapped: the E16 shows the Song page. See [Adding a device](#adding-a-device). |
