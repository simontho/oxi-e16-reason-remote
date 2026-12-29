# OXI E16 Remote for Reason

A Reason Remote control surface for the [OXI E16](https://oxiinstruments.com/) that turns it into a dedicated, self-labelling controller for Reason's devices.

Click a device in Reason and the E16 follows it: the screen shows the device's name, the page, and a label for each of the 16 knobs, and each knob's ring lights in a colour that tells you what it does (envelope, filter, pitch, modulation…). Turn a knob and the header shows the parameter and its value. With no device selected, the E16 becomes a transport and song controller.

> Unofficial. Not made or supported by OXI Instruments or Reason Studios.

## Features

- **34 devices mapped**, most on several pages (up to 12): Reason's synths, samplers, drum machines, players and effects, the mixer channel strip, and a few Rack Extensions. Full list: [docs/DEVICES.md](docs/DEVICES.md).
- **Its own screen layout.** The device and page name in the header, a 4-character label in each knob's cell (`Freq`, `Reso`, `Sust`), the knob you're using highlighted, and the parameter's value in the header while you turn.
- **Rings coloured by function.** Envelope rose, filter blue, pitch green, tone cyan, modulation purple, level white, effects orange, sequencing pink.
- **Pages on Shift.** Hold Shift to see the device's pages and press a push to jump to one.
- **Pushes do things too.** Each page has its own set of switches on the pushes (filter on, sync, mute, pattern select…).
- **Patch browsing on knob 16.** One patch per detent, however fast you turn, with the patch name in the header.
- **Song page.** Play / Stop, Record, Loop, tempo, click, locators, undo / redo, loop points, and track select. It shows whenever no mapped device is selected, and Shift + push 15 brings it up over any device.

## Requirements

- OXI E16, firmware 1.3.1 or later (it uses the E16's Remote mode).
- Reason with Remote control surface support. Tested with Reason 13.5.1 on macOS and an E16 with firmware 1.3.1 (hardware V5). Windows should work but hasn't been tested yet.
- The E16 connected over USB.
- Nothing to install on the E16: the surface uses the E16's built-in Remote mode, so no script or scene is needed.

## Install

1. **Quit Reason.**
2. Download the latest release zip from the [Releases](../../releases) page and unzip it.
3. Copy the files into Reason's Remote folder (create any folder that doesn't exist):

   | File | macOS | Windows |
   |---|---|---|
   | `OXI_E16_Remote.lua`, `OXI_E16_Remote.luacodec`, `OXI_E16_Remote.png` | `~/Library/Application Support/Propellerhead Software/Remote/Codecs/Lua Codecs/OXI Instruments/` | `%APPDATA%\Propellerhead Software\Remote\Codecs\Lua Codecs\OXI Instruments\` |
   | `OXI_E16_Remote.remotemap` | `~/Library/Application Support/Propellerhead Software/Remote/Maps/OXI Instruments/` | `%APPDATA%\Propellerhead Software\Remote\Maps\OXI Instruments\` |

   On macOS, `~/Library` is hidden: in Finder, press Cmd + Shift + G and paste the path.
4. Start Reason and open **Preferences → Control Surfaces → Add manually**. Choose **OXI Instruments → OXI E16 Remote**.
5. Set **MIDI Input = OXI E16 Port 1** and **MIDI Output = OXI E16 Port 2**. (Reason can't open Port 1 for output; the E16 also listens on Port 2.)
6. Make sure **Use with Reason** is ticked for OXI E16 Remote, and **off** for any other surface that uses the E16.

The E16 switches into Remote mode and shows the Song page. Click a device in the rack and the E16 follows it.

**Updating:** remove the surface in Preferences, quit Reason, replace the files, then add the surface again. Reason caches a surface's controls, so re-adding is needed whenever a release adds new ones.

## Quick start

| Do this | To |
|---|---|
| Select a device in Reason (click it, or select its track) | Control it from the E16 |
| Turn a knob | Change the parameter; the header shows its name and value |
| Press a push | Toggle the switch under that knob on the current page |
| Hold **Shift** | See the device's pages |
| **Shift** + push 1–12 | Go to that page |
| **Shift** + push 15 | Song page over the current device (again: back) |
| **Shift** + push 16 | Leave Remote mode and use your E16 scenes until you select another device |
| Knob 16 on page 1 | Browse patches |

The full guide, including the Song page layout and troubleshooting, is in [docs/USER_GUIDE.md](docs/USER_GUIDE.md).

## Important: Remote mode and your E16 scenes

While this surface is active, Reason holds the E16 in **Remote mode**. Your E16 scenes and scripts don't run, and the E16 can't leave Remote mode on its own. To get your scenes back, press Shift + push 16, turn the surface's "Use with Reason" off, or quit Reason.

**Uploading scripts or scenes from the OXI App doesn't work while the E16 is in Remote mode.** Turn the surface off first. If uploads still fail, power-cycle the E16.

## Files

The folders mirror Reason's Remote folder, so each file's folder says where it goes.

```
Remote/Codecs/Lua Codecs/OXI Instruments/
  OXI_E16_Remote.lua          the codec: screen, rings, pages, Song page
  OXI_E16_Remote.luacodec     registers "OXI Instruments / OXI E16 Remote" with Reason
  OXI_E16_Remote.png          the controller picture Reason shows
Remote/Maps/OXI Instruments/
  OXI_E16_Remote.remotemap    which knob and push drives which parameter, per device
docs/USER_GUIDE.md            how it works, the Song page, customising, troubleshooting
docs/DEVICES.md               every device's pages, knob by knob
CHANGELOG.md, LICENSE
```

## Customising

The map is a plain-text Reason `.remotemap` file: you can change which parameter a knob drives by editing it (keep the tab characters). See [Customising](docs/USER_GUIDE.md#customising) in the user guide for the rules, including how to make the rings brighter.

## Older version

Before 1.0, this repo held a different, simpler codec (v1.4, surface "OXI Instruments / OXI E16"): it switched the E16's own scenes by Program Change and needed a matching E16 scene for each device. It is kept in [legacy/v1.4](legacy/v1.4) and under the `v1.4` tag. You don't need it for 1.0. If both are installed, only one may have "Use with Reason" on.

## Credits and licence

Made by Simon Ho. Thanks to OXI Instruments for documenting the E16's Remote mode. Released under the [MIT licence](LICENSE).

OXI E16 is a product of OXI Instruments. Reason and Rack Extension are trademarks of Reason Studios. Other device names belong to their makers.
