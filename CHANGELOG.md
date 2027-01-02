# Changelog

## 1.3.0 (2027-01-01)

The first release since 1.1.0: 1.2 was never published, and its feature, Morph, is in this one.

### Added

- **Morph.** Shift + push 13 opens a page that stores up to four states of the device in focus, the points A to D. One knob goes along them, and a push goes straight to one, at once or as a glide of up to 60 seconds. Random fills a point with a variation of your sound and leaves level and pitch alone. Each device keeps its own points while Reason runs. See [Morph](docs/USER_GUIDE.md#morph) in the user guide.
- **Loop.** Shift + push 14 opens a page that records your knob turns and plays them back in step with Reason, through tempo changes, Reason's loop and jumps. Up to 12 knobs per device, each with its own length from 1 beat to 16 bars. Stopping a loop puts its knob back. Loops of several knobs fill Reason's Undo history within seconds: read [Loop](docs/USER_GUIDE.md#loop) in the user guide first.

### Changed

- **Shift + push 14 pins the Song page only while you are on it.** From a device page, press Shift + push 15 first. Over a device, Shift + push 14 is the Loop page.
- **Updating needs the surface removed and added again,** because it has two new controls (the song position and the tempo). The steps are in the [README](README.md#updating-to-a-new-version).
- The QuickStart guide has a page on Morph and Loop.

### Fixed

- A cell could keep showing the previous page if you opened and closed a page very quickly.

## 1.1.0 (2026-12-31)

### New devices

43 more devices, 77 in all:

- **Instruments:** Klang, Rytmik, MIDI Out Device.
- **Effects:** RV7000, Scream 4, The Echo, Pulveriser, BV512 Vocoder, Neptune, Audiomatic, Quartet, Sweeper, Synchronous, Softube Guitar Amp and Bass Amp, Channel EQ, Channel Dynamics, Master Bus Compressor, Stereo Tool.
- **MClass and half-rack effects:** MClass Equalizer, Stereo Imager, Compressor and Maximizer, RV-7, DDL-1, D-11, ECF-42, CF-101, PH-90, UN-16, COMP-01, PEQ-2.
- **Players:** RPG-8, PolyStep Sequencer, Note Echo, Note Tool, Random Tool, Scales & Chords.
- **Utilities and mixers:** Gain Tool, Pulsar, Mixer 14:2, Line Mixer 6:2, Master Section.

The new devices share one color per family on the patch knob: lilac for instruments, orange for effects, periwinkle for players, light blue-gray for utilities and mixers.

### Changed

- **Every page follows the device's front panel.** Knobs sit where the panel has them, and a switch is the push under the knob it belongs to. 29 of the devices from 1.0 have new layouts. The [device list](docs/DEVICES.md) has every page.
- **The Song page's Main page has the controls you use most:** Play / Stop, New Alternative Take, Record, Loop, Rewind, Fast Forward, Undo, Redo, tempo, track select, the loop's left and right beat, bar position, patch select for the selected track's device, and Click. Click level, pre-count bars and pre-count on / off, tempo decimal, beat position and the locators move to Edit.
- A new surface picture: a drawing of the E16 seen from the front and above, on a transparent background.

### Added

- **Outlines** on device pages show the panel's sections: a thin line round each set of two or more touching knobs of one section.
- **Pin the Song page** with Shift + push 14: the E16 stays on it while you select devices in Reason (header `Song Pin Main 1`). Shift + push 14 again, or Shift + push 15, unpins and goes back to the device in focus.
- New knobs: Dry Pan on the Alligator, Drum 16's Bus FX send on Kong, and pitch fine, filter type, LFO wave and LFO destination on every EDS06s channel, which also browses patches on knob 16 now.
- The user guide explains locking the surface to an effect, utility or player, a second way to control one without a sequencer track.

### Fixed

- The Drum Sequencer's Mute and Solo pushes sat under Shuffle and Reset knobs, which belong to the patterns, not the drums. Drums are now on page `Lane` and patterns on page `Ptn`.

## 1.0.0 (2026-12-27)

The first public release.

- Drives the OXI E16's Remote mode: the codec draws the whole screen (device, page, a 4-character label per knob, the value in the header while you turn) and the rings.
- 34 devices mapped, most on several pages (up to 12), with switches on the pushes: Reason's synths, samplers, drums, players, effects, the mixer channel strip, the Combinator and a few Rack Extensions. New in this release: Screenprint.
- Our own label for every knob, chosen so that no two knobs on a page look alike.
- Rings colored by function: envelope, filter, pitch, tone, modulation, level, effects, sequencing.
- Pages on Shift, each page knob in its page's main color.
- Patch browsing on knob 16, one patch per detent.
- The Song page: Reason's transport, tempo, click, locators, loop and undo. Push 1 is Play / Stop.

Developed privately as codec v7–v9.5, 2026-12-22 to 12-27.
