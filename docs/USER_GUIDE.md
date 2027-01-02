# OXI E16 Remote: user guide

This guide explains what the OXI E16 Remote surface does in Reason, how to read the E16's screen and rings while it runs, the Song page, how to customize the map, and what to do when something goes wrong. Installation is in the [README](../README.md#install).

## Contents

- [How it works](#how-it-works)
- [The screen](#the-screen)
- [The rings](#the-rings)
- [Knobs and pushes](#knobs-and-pushes)
- [Pages and Shift](#pages-and-shift)
- [Browsing patches](#browsing-patches)
- [Morph](#morph)
- [Loop](#loop)
- [The Song page](#the-song-page)
- [Devices](#devices)
- [Customizing](#customizing)
- [Troubleshooting](#troubleshooting)

## How it works

The E16 has a **Remote mode** in which a computer takes over its screen and knob rings over MIDI. This surface is a Reason Remote codec that uses it: Reason tells the codec which device has focus and every parameter's name and value, and the codec draws the E16's screen and lights its rings to match. Nothing runs on the E16 itself; you don't load a scene or script.

Reason gives a device the E16's focus when you **click the device** in the rack or **select its track** in the sequencer. The E16 follows whatever has focus. Reason's surface locking (Options → Surface Locking…) keeps the E16 on one device while you work elsewhere.

**Effects, utilities and players: a sequencer track, or lock the surface to them.** Reason creates a track for every instrument, but not for an effect, a utility or a player. A device inside a Combinator, or in a mixer channel's insert area, follows the same rule. There are two ways to control one:

- **Give it a sequencer track.** Right-click the device in the rack and choose Create Track once; after that, select its track and the E16 follows the selection. With the Combinator's track selected, the E16 shows the Combinator.
- **Lock the surface to it.** Lock the OXI E16 Remote to it from the device's right-click menu. The E16 stays on that device until you unlock it, wherever you click; no track needed.

While the surface is active, the E16's own scenes and scripts don't run, and its own looper, snapshots and morph aren't available. The surface has a [Morph](#morph) and a [looper](#loop) of its own. See [Leaving Remote mode](#leaving-remote-mode).

## The screen

```
┌──────────────────────────────┐
│ SubTract Main 1              │  header: device, page name, page number
├──────────────────────────────┤
│╭─────────────────────╮╭─────╮│
││ Freq   Reso   Trac  ││ Env ││  knobs 1–4    Filter 1 (1–3)
│╰─────────────────────╯│     ││
│╭──────────────────────╯     ││
││ FAtt   FDec   FSus   FRel  ││  knobs 5–8    Filter Envelope (4–8)
│╰────────────────────────────╯│
│╭────────────────────────────╮│
││ Atta   Deca   Sust   Rele  ││  knobs 9–12   Amp Envelope
│╰────────────────────────────╯│
│╭─────────────╮               │
││ Frq2   Res2 │ Mast   Patch  │  knobs 13–16  Filter 2 (13–14)
│╰─────────────╯               │
└──────────────────────────────┘
```

- **Header:** the device's name as Reason shows it in the rack (a device you rename shows its new name), the page name and its number.
- **Cells:** one per knob, laid out like the knobs. Each shows a 4-character label for the knob's parameter, usually the first four letters of its key word: `Freq` for Filter Freq, `Sust` for Amp Env Sustain. Where two knobs on a page would read the same, the label takes a letter or number from what tells them apart: `Deca` (Amp Env Decay) beside `FDec` (Filter Env Decay), `M2D1` for Mod 2's first destination. An empty cell is an unused knob.
- **Outlines** show the sections of the device's front panel. A thin line runs round every set of two or more touching knobs of one section: on SubTractor's Main page, Filter 1 (knobs 1–3), the Filter Envelope with its Amount above it (4–8), the Amp Envelope (9–12) and Filter 2 (13–14). A knob alone in its section and the patch knob get no outline, and neither does a page that is all one section (Kong's pad pages, Thor's step pages). The Song page and the Shift overlay have none. The ring colors are separate: they show what a knob does (see [The rings](#the-rings)).
- **The highlighted cell** (black on white) is the last knob you turned or pushed. Turn two knobs at once and both stay highlighted. The highlight covers its part of an outline.
- **The value:** for one second after you turn a knob or press a push, the header shows the parameter's short name and its value (`ON` / `OFF` for a push). The labels stay put, so two envelopes' `Sust` knobs are told apart by their row and by the header as you turn them.

## The rings

Each knob's ring shows the parameter's value, in a color that tells you what kind of parameter it is:

| Color | Function | Examples |
|---|---|---|
| Rose | Envelope | Attack, Decay, Sustain, Release |
| Blue | Filter | Freq, Resonance, Filter Env Amount |
| Green | Pitch | Octave, Semi, Tune, Portamento |
| Cyan | Tone | Wave, Shape, Timbre, Drive |
| Purple | Modulation | LFO Rate, Mod Amount, matrix sources |
| White | Level | Volume, Gain, Pan, Mix |
| Orange | Effects | Delay, Reverb, Chorus |
| Pink | Sequence | Steps, Patterns, Gate, Swing |

Knob 16 (the patch knob) lights in the device's own color. The devices added in 1.1 share one color per family: lilac for instruments, orange for effects, periwinkle for players, light blue-gray for utilities and mixers. The header tells you which device it is. A parameter that doesn't fit any group shows the device color, dimmed. Parameters that go from negative to positive (pan, bipolar amounts, fine tune) draw their ring from the center.

The rings are kept deliberately dim so the colors stay distinct in a dark room. To make them brighter, see [Ring brightness](#ring-brightness).

## Knobs and pushes

- **Knobs** turn the parameter on their cell. They are endless and accelerate when turned fast.
- **Pushes** are the switches on each page: the push under a knob toggles or triggers the switch mapped there for that page (for example Filter On under a filter knob, a section's On under its first knob, or Pattern 1–8 on a sequencer's pattern page). A push's state shows in the header (`ON` / `OFF`) as you press it. See [DEVICES.md](DEVICES.md) for what each push does.

## Pages and Shift

Most devices have several pages (up to 12). Hold **Shift** to see them:

- Knobs 1–n show the page names. The current one is highlighted and its ring is full; the other pages' rings show in the color of that page's main function, dimmed.
- The header shows `PG 3/8` (page 3 of 8).
- **Shift + push 1–12** goes to that page.
- **Shift + push 13** opens the device's [Morph page](#morph) (shown as `Mrph` on knob 13).
- **Shift + push 14** opens the device's [Loop page](#loop) (shown as `Loop` on knob 14; its ring is green while loops play and red while recording is on). On the Song page it pins the page instead (see [Pinning the Song page](#pinning-the-song-page)).
- **Shift + push 15** brings up the [Song page](#the-song-page) (shown as `Song` on knob 15).
- **Shift + push 16** (`EXIT`) leaves Remote mode. See below.

The E16 remembers the page while you change patches on the same device, and goes back to page 1 when you select a different device.

### Leaving Remote mode

The E16 can't leave Remote mode on its own. To use your E16 scenes again:

- **Shift + push 16:** back to the E16's scenes until Reason gives another device focus, which brings Remote mode back.
- To stop it for the session, untick **Use with Reason** for OXI E16 Remote in Preferences → Control Surfaces, or quit Reason.
- If the E16 stays in Remote mode after that (no scenes, no response to the OXI App), power-cycle it.

## Browsing patches

On page 1 of most instruments, **knob 16** is the patch knob (`Patch`). Each detent loads the next or previous patch, one at a time however fast you turn, and the header shows the patch's name. A few devices (Kong, the Combinator) use page 1 for their own controls instead.

## Morph

Morph stores up to four states of a device, the points A to D, and moves between them: with one knob, with a push, or on its own over time. **Shift + push 13** opens the Morph page of the device in focus:

| Cell | Knob | Push |
|---|---|---|
| 1 `Mrph` | Goes along the path from point to point | Goes to the next point; from the last one, to the first |
| 2 `Rand` | How far Random goes, 0–100% (25% to start with) | Hold it and push a point: a random variation |
| 3 `Stor` | | Hold it and push a point: store over it |
| 4 `Clr` | | Hold it and push a point: clear it. Hold it and push 1 (`All`): clear all four |
| 5–8 `A`–`D` | The glide time to that point | An empty point (`SetA`–`SetD`): store it. A stored point (`A`–`D`): go there |
| 9–16 | | |

Cells 9–16 show the first 8 knobs that differ between any of the points, moving as you morph. The point you are at is highlighted. A tap on `Rand`, `Stor` or `Clr` alone does nothing.

1. Press Shift + push 13, then push 5. The sound is stored as A.
2. Press Shift + push 1 and turn whatever you like, on any page of the device.
3. Press Shift + push 13, then push 6. The sound is stored as B.
4. Turn knob 1. The header shows the two points you are between and how far you are: `A>B         45%`. At a point it shows how many knobs Morph moves: `At B    6 knobs`.
5. For more points, change the sound again and push 7 or 8.

**The path.** Knob 1 goes through the stored points in order and skips empty ones: with A, C and D stored, it goes A, C, D. It always stops at a point before it goes past, however fast you turn. Ring 1 shows where you are on the whole path.

**Glide.** Knobs 5–8 set how long it takes to get to each point: Off (at once), 0.1 to 1 second, up to 10 seconds in half seconds, up to 60 in steps of 5. Push the point, and the knobs move there on their own, straight from where they are.

- Push the same point again, or push 1, to arrive at once. Push another point to go there instead.
- Turn knob 1 to take over by hand.
- A glide goes on when you leave the Morph page, also on the Song page. A knob you turn during a glide drops out of it and stays where you put it.
- It stops where it is when you select another device, browse patches with the patch knob, or leave Remote mode. Push the point again to go on.

**Random.** Hold push 2 and push a point. The point is filled with a variation of the sound you hear, and you go there. Knob 2 sets how far each knob may go toward a random value of its own. Push the point again for another variation: as long as you don't change the sound in between, each one starts from the same sound. If nothing is stored yet, your sound is stored as A first, so use B, C or D. Level and pitch knobs (white and green rings) stay where they are.

**Going in and out.** Shift + push 13 again goes back to the page you left, and Shift + push 1–12 goes to any page. From the Song page, Shift + push 13 opens the Morph page of the device in focus and unpins the Song page. Selecting another device leaves the Morph page.

**What it stores.** Every knob on all of the device's pages, whether or not you can see it, except:

- the patch knob
- switches, on pushes or on knobs
- knobs that pick a pattern, a preset or a kit, such as Pattern Select
- knobs that change what other knobs do, such as Grain's Algorithm
- modulation sources and destinations

Only the knobs that differ between points ever move. With a single point stored, none do.

**Changes by hand.** If you change a moving knob by hand, load a patch or play back automation, the next turn of knob 1 or push of a point puts it back. To keep a change, store it: hold push 3 and push the point. Clearing a point moves no knobs, even if you are at it.

**How exactly the points come back.** If you set the points by turning the E16's knobs or with Random, they come back exactly. There is one exception, for knobs with a fine range (most knobs on the newer devices, which show values like 64.9%). Reason lets a control surface move those only in steps of 1% from where they are. If you set one with the mouse or a patch change between storing two points, or turn it until it stops at its end, a point can come back about 1% off at most, usually less than half. It lands on the same value every time.

**How long it lasts.** Each device has its own points, glide times and Random amount, kept under the device's name while Reason runs. Select another device and come back, and they're still there. They are gone when you quit Reason, switch the surface off, or rename the device. Two devices of the same type with the same name share them. They aren't saved with the song.

## Loop

Loop records your knob turns and plays them back in step with Reason, over and over. Each knob has its own loop with its own length, up to 12 knobs per device. **Shift + push 14** opens the Loop page of the device in focus:

| Cell | Knob | Push |
|---|---|---|
| 1 `Rec` | | Recording on, and back to the page you came from. Again: off |
| 2 `Play` / `Stop` | | Starts or stops all loops of this device |
| 3 `Len` | The length of what you record next: 1, 2 or 3 beats, 1 bar, 6 beats, 2, 3, 4, 6, 8, 12 or 16 bars | |
| 4 `Clr` | | Hold it and push a knob's cell: clear that loop. Hold it and push 1 (`All`): clear all |
| 5–16 | The looped knobs, in the order you recorded them. Turn one as on its own page | Mute that knob's loop, or bring it back |

On this page a highlighted cell means "on". Ring 2 goes round once per set length, ring 3 shows the length, and the rings of the looped knobs move as they play (dimmed when muted).

1. Start the song in Reason.
2. Press Shift + push 14 and choose a length with knob 3.
3. Push 1. You are back on the device page, with a `*` in the header: `SubTract*Main 1`.
4. Turn a knob. Its ring is red while it records. After one round of the length you chose, it plays back.
5. Turn more knobs while the first ones play. For another length, change it on the Loop page in between.
6. Press Shift + push 14, then push 1, to end recording. While loops play, the header shows `>`: `SubTract>Main 1`.

> [!WARNING]
> **Loops fill Reason's Undo history.** While loops of several knobs run, Reason counts almost every move as an edit of its own. Within seconds your earlier edits are pushed out, and you can't undo them any more. Save the song first. If you record the loops as automation (see below), the whole recording is a single Undo step.

**Recording.** A recording starts when you first turn the knob and lasts one round. If you hold the knob still, that is recorded too. If you go on turning after the round is over, the loop waits until you have let the knob rest for a quarter of a second. To record a knob again, turn it with recording on: the new recording replaces the old one, which can't be brought back. Recording also ends when you select another device, browse patches with the patch knob, or leave Remote mode. With 12 knobs looping, a 13th isn't recorded and the header shows `Loop full`.

**In step with Reason.** A loop's place comes from the song position, so it stays in step when you change the tempo, use Reason's loop or jump to another bar. Reason's Play and Stop start and stop the loops too, unless you stopped them with push 2. With Reason stopped, push 2, or turning a knob with recording on, runs the loops alone at the song's tempo.

- A bar here is always four quarter notes. In 3/4, use 3 beats, 6 beats, 3 bars, 6 bars or 12 bars.
- Loops are good for sweeps and loose for hard rhythms: a knob moves about three times per 16th note at 120 BPM, and a sudden jump can land up to 50 ms late.

**Stopping puts the knobs back.** When you stop, mute or clear a loop, its knob goes back to where it was before the loop moved it. Reason's Stop and leaving Remote mode do the same.

**Turning a looped knob by hand.** With recording off, the knob drops out of its loop and stays where you put it. The loop is kept: push its cell on the Loop page to bring it back. If you move a looping knob with the mouse, or automation moves it, the loop takes it back within a moment.

**Only the device in focus.** The surface can only move the knobs of the device Reason gives it. When you select another device, the loops stop where they are. When you come back, they go on in step.

- **To keep a loop running while you work elsewhere,** lock the OXI E16 Remote to the device from its right-click menu in the rack.
- **To keep a loop for good,** record it as automation: press Record in Reason, let the longest loop go round once, stop, and clear the loop on the Loop page. From then on Reason plays it, also while you work on other devices.

**What can loop.** The same knobs that [Morph](#morph) stores. The patch knob, switches, knobs that pick patterns, presets or kits, and modulation sources and destinations aren't recorded, and neither are pushes.

**Together with Morph.** Morph, its glides and Random leave a knob alone while it loops, and move the others. Storing a point takes a looping knob's value from before the loop. Turning `Mrph` isn't recorded.

**The patch knob** stops the loops, and nothing goes back, because it is another sound. Push 2 runs them on the new patch.

**How long they last.** Like Morph's points, loops are kept under the device's name until you quit Reason, switch the surface off or rename the device. Two devices of the same type with the same name share them. They aren't saved with the song. Like a point in Morph, a knob with a fine range can come back up to about 1% off if you set it with the mouse or ran it into its end.

## The Song page

The Song page controls Reason's transport and song. It shows on its own when no device has focus, or when the focused device isn't one the map knows. **Shift + push 15** brings it up over any device; press it again (or select another device) to go back. To keep it up while you click around in Reason, [pin it](#pinning-the-song-page).

The Song page keeps its rings dark until you use something, so a lit ring always means something: **Play** is green while the song plays, **Record** red while recording, and switches like Loop and Click white while on. A knob's ring lights white while you turn it.

### Page 1, Main

The controls you use most: the transport, undo, the loop's ends and the selected track.

| | Knob | Push |
|---|---|---|
| 1 | | **Play / Stop** (starts the song; press again to stop) |
| 2 | | New alternative take |
| 3 | | Record |
| 4 | | Loop on / off |
| 5 | | Rewind |
| 6 | | Fast forward |
| 7 | | Undo |
| 8 | | Redo |
| 9 | Tempo (BPM) | Tap tempo |
| 10 | Select track | |
| 11 | Left loop beat | |
| 12 | Right loop beat | |
| 13 | Bar position | Return to zero |
| 14 | Select patch for the selected track's device | |
| 15 | | Click on / off |
| 16 | | |

### Page 2, Edit

| | Knob | Push |
|---|---|---|
| 1 | | Go to left locator |
| 2 | | Go to right locator |
| 3 | | New overdub |
| 4 | | |
| 5 | | Auto-quantize |
| 6 | | Reset automation override |
| 7 | | Mute the selected track |
| 8 | | Solo the selected track |
| 9 | Left loop bar | Move loop left |
| 10 | Right loop bar | Move loop right |
| 11 | Click level (`CVol`) | |
| 12 | Pre-count bars (`PreB`) | |
| 13 | Tempo (decimal) | |
| 14 | Beat position | |
| 15 | | Pre-count on / off |
| 16 | | |

### Pinning the Song page

Normally, selecting a device takes the E16 off the Song page. On the Song page, **Shift + push 14** (`Pin`) pins it. From a device page that takes two steps: Shift + push 15 for the Song page, then Shift + push 14.

- The header reads `Song Pin Main 1`.
- While it's pinned, the E16 stays on the Song page whatever you click or select in Reason. It still keeps track of the device in focus behind it.
- **Shift + push 14** again, or **Shift + push 15**, unpins it and goes back to the device now in focus: its page 1 if you selected another device while pinned, otherwise the page you left. With no mapped device in focus, the Song page stays.
- In the Song page's Shift overlay, `Pin` is highlighted and its ring is full while pinned, dimmed otherwise.
- The pin isn't saved: Reason starts unpinned.

Pin is not Reason's surface locking: locking keeps the E16 on one device, and Pin keeps it on the Song page.

## Devices

77 devices are mapped. [DEVICES.md](DEVICES.md) shows every page of every device, knob by knob and push by push.

| Group | Devices |
|---|---|
| Synths and instruments | SubTractor, Thor, Europa, Malström, Monotone, Polytone, Grain, Objekt, ID8, Klang, MIDI Out Device, BI*, Macro* |
| Samplers and loops | NN-XT, NN-19, Mimic, Dr. Octo Rex |
| Drums | Kong, Redrum, Rytmik, BeatMap, EDS06s Drum Synth* |
| Players and sequencers | Matrix, RPG-8, Bassline Generator, Chord Sequencer, Dual Arpeggio, Drum Sequencer, PolyStep Sequencer, Note Echo, Note Tool, Random Tool, Scales & Chords, Euclidean Rhythms*, Multiplex*, Screenprint* |
| Effects | RV7000, Scream 4, The Echo, Pulveriser, Alligator, Ripley, BV512 Vocoder, Neptune, Audiomatic, Quartet, Sweeper, Synchronous, Softube Guitar Amp and Bass Amp, Channel EQ, Channel Dynamics, Master Bus Compressor, Stereo Tool, Sidechain Tool, Ring5*, Bead5* |
| MClass and half-rack effects | MClass Equalizer, Stereo Imager, Compressor and Maximizer; RV-7, DDL-1, D-11, ECF-42, CF-101, PH-90, UN-16, COMP-01, PEQ-2 |
| Utilities | Gain Tool, Pulsar |
| Mixers and containers | Mixer channel strip, Master Section, Mixer 14:2, Line Mixer 6:2, Combinator |

\* Rack Extensions. If you don't own one, its map is simply never used.

Not mapped: Pangea, Humana, Radical Piano, the Spider mergers and splitters, and the ReGroove mixer. On those the E16 shows the Song page.

Notes:

- **Effects, utilities and players** need a sequencer track, or the surface locked to them, before the E16 shows them (see [How it works](#how-it-works)).
- **Mixer channel strip:** the E16 follows the strip when you select the channel's track in the sequencer (if the channel has no track, right-click its Mix Channel device in the rack and choose Create Track). Clicking the strip in the Main Mixer doesn't move the E16. On page 1, knobs 5–8 and pushes 5–8 are meant for the insert FX's controls, but Reason currently leaves them blank.
- **Combinator:** page 1 is the Combinator's own knobs and buttons.
- **Kong:** its pages are per function (level, decay, tone, pitch…), with each pad's switches on the pushes. The pads run from the bottom row up, as on its panel: pad 1 is knob 13 and pad 13 is knob 1.

## Customizing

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

### Page names and colors

Each device's row in `SCOPES` (in `OXI_E16_Remote.lua`) holds its page names (up to 4 characters each, separated by spaces), its push banks and its color. The number of page names must match the pages the map uses.

### Ring brightness

`RING_TOP` near the top of `OXI_E16_Remote.lua` sets how bright the rings are (default 5; OXI's own colors go up to about 22). Higher is brighter; below 5 the colors start to look alike.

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
| An effect, a utility or a player isn't followed | Give it a sequencer track (right-click it in the rack, choose Create Track, then select the track), or lock the OXI E16 Remote to it from the device's right-click menu (see [How it works](#how-it-works)). This also applies to a device inside a Combinator or in a channel's inserts. |
| The E16 leaves the Song page when you click a device | Pin it: on the Song page, Shift + push 14 (see [Pinning the Song page](#pinning-the-song-page)). |
| A loop doesn't play | Check that Reason is playing, or push 2 on the Loop page. A dimmed ring there is a muted loop: push its cell. Loops only play on the device in focus (see [Loop](#loop)). |
| Undo doesn't reach earlier edits | Loops, and glides of several knobs, fill Reason's Undo history (see [Loop](#loop)). |
| A device isn't followed | It isn't mapped: the E16 shows the Song page. See [Adding a device](#adding-a-device). |
