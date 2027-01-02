# OXI E16 Remote for Reason

A Reason Remote control surface for the [OXI E16](https://oxiinstruments.com/) that turns it into a dedicated, self-labeling controller for Reason's devices.

Click a device in Reason and the E16 follows it: the screen shows the device's name, the page, and a label for each of the 16 knobs, and each knob's ring lights in a color that tells you what it does (envelope, filter, pitch, modulation…). Turn a knob and the header shows the parameter and its value. With no device selected, the E16 becomes a transport and song controller.

**New here?** The [QuickStart guide (PDF)](docs/QUICKSTART.pdf) shows how it works in seven pages of pictures.

> Unofficial. Not made or supported by OXI Instruments or Reason Studios.

## Features

- **77 devices mapped**, on up to 12 pages each: Reason's synths, samplers, drum machines, players, effects, utilities and mixers, and a few Rack Extensions. Full list: [docs/DEVICES.md](docs/DEVICES.md).
- **Laid out like the front panel.** Knobs sit where the device's panel has them, a switch is the push under its knob, and thin outlines show the panel's sections.
- **Its own screen layout.** The device and page name in the header, a 4-character label in each knob's cell (`Freq`, `Reso`, `Sust`), the knob you're using highlighted, and the parameter's value in the header while you turn.
- **Rings colored by function.** Envelope rose, filter blue, pitch green, tone cyan, modulation purple, level white, effects orange, sequencing pink.
- **Pages on Shift.** Hold Shift to see the device's pages and press a push to jump to one.
- **Pushes do things too.** Each page has its own set of switches on the pushes (filter on, sync, mute, pattern select…).
- **Patch browsing on knob 16.** One patch per detent, however fast you turn, with the patch name in the header.
- **Morph.** Store up to four states of a device and move between them with one knob, a push, or a glide of up to 60 seconds. Random makes variations of your sound.
- **Loop.** Record knob turns and hear them play back in step with Reason, up to 12 knobs per device, each with its own length. Loops of several knobs fill Reason's Undo history: read [Loop](docs/USER_GUIDE.md#loop) in the user guide first.
- **Song page.** Play / Stop, Record, Loop, tempo, click, locators, undo / redo, loop points, and track select. It shows whenever no mapped device is selected, and Shift + push 15 brings it up over any device. Pin it (Shift + push 14 on the Song page) to keep it up while you click around in Reason.

## Requirements

| You need | Notes |
|---|---|
| **OXI E16** with firmware **1.3.1** or later | Connected to your computer over USB. |
| **Reason** | Tested with Reason 13.5.1 on macOS. Windows should work but hasn't been tested yet. |

> [!NOTE]
> **Nothing to install on the E16.** The surface uses the E16's built-in Remote mode, so you don't need any E16 script or scene.

## Install

Installing takes about five minutes. You copy four files into Reason's Remote folder, then add the surface in Reason's preferences.

### Step 1: Quit Reason

Reason only looks for new control surfaces when it starts.

### Step 2: Download the files

1. Go to the [Releases](../../releases) page.
2. Download the latest `oxi-e16-reason-remote-….zip` and unzip it.

Inside the unzipped folder there is a `Remote` folder. It has the same layout as Reason's own Remote folder:

```
Remote/
├── Codecs/Lua Codecs/OXI Instruments/
│   ├── OXI_E16_Remote.lua
│   ├── OXI_E16_Remote.luacodec
│   └── OXI_E16_Remote.png
└── Maps/OXI Instruments/
    └── OXI_E16_Remote.remotemap
```

### Step 3: Open Reason's Remote folder

<details open>
<summary><b>macOS</b></summary>

1. In Finder, press **Cmd + Shift + G**.
2. Paste this path and press **Return**:

   ```
   ~/Library/Application Support/Propellerhead Software/Remote
   ```

</details>

<details open>
<summary><b>Windows</b></summary>

1. Press **Windows + R**.
2. Paste this path and press **Enter**:

   ```
   %APPDATA%\Propellerhead Software\Remote
   ```

</details>

### Step 4: Copy the files

Copy each file from the download into the same folder inside Reason's Remote folder:

| Copy these files | Into this folder inside `Remote` |
|---|---|
| `OXI_E16_Remote.lua`<br>`OXI_E16_Remote.luacodec`<br>`OXI_E16_Remote.png` | `Codecs` › `Lua Codecs` › `OXI Instruments` |
| `OXI_E16_Remote.remotemap` | `Maps` › `OXI Instruments` |

> [!TIP]
> If the `OXI Instruments` folder doesn't exist yet, create it. Name it exactly `OXI Instruments`.

### Step 5: Add the surface in Reason

1. Start Reason.
2. Open the preferences:
   - **macOS:** **Reason** menu › **Preferences…**
   - **Windows:** **Edit** menu › **Preferences…**
3. Click the **Control Surfaces** tab.
4. Click **Add manually**.
5. Choose:

   | Setting | Choose |
   |---|---|
   | **Manufacturer** | OXI Instruments |
   | **Model** | OXI E16 Remote |
   | **MIDI Input** | OXI E16 Port 1 |
   | **MIDI Output** | OXI E16 Port **2** |

6. Click **OK**.
7. Make sure **Use with Reason** is ticked for **OXI E16 Remote**.

> [!IMPORTANT]
> Use **Port 2** for the output, not Port 1. Reason can't send to Port 1, and the E16 listens on Port 2 too.
>
> If another control surface also uses the E16, untick its **Use with Reason**. Only one surface can use the E16 at a time.

### Step 6: Check that it works

- The E16's screen changes to the **Song page**: `Song     Main 1` at the top, with labels such as `Play`, `Rec` and `Loop`.
- Click a device in Reason's rack, for example a SubTractor. The E16 shows its name and its knob labels.

It works. Continue with [Quick start](#quick-start).

If nothing changes on the E16, see [Troubleshooting](docs/USER_GUIDE.md#troubleshooting) in the user guide.

### Updating to a new version

Reason remembers a surface's controls, so remove and re-add the surface when you update:

1. In Reason's preferences, **Control Surfaces** tab: select **OXI E16 Remote** and click **Delete**.
2. Quit Reason.
3. Copy the new files over the old ones (steps 2 to 4).
4. Start Reason and add the surface again (step 5).

## Quick start

| Do this | To |
|---|---|
| Select a device in Reason (click it, or select its track) | Control it from the E16 |
| Select an effect, utility or player | Give it a sequencer track first (right-click it, **Create Track**), or lock the surface to it: see [How it works](docs/USER_GUIDE.md#how-it-works) |
| Turn a knob | Change the parameter; the header shows its name and value |
| Press a push | Toggle the switch under that knob on the current page |
| Hold **Shift** | See the device's pages |
| **Shift** + push 1–12 | Go to that page |
| **Shift** + push 13 | Morph page: store up to four states of the device and move between them with one knob, a push, or a timed glide (again: back). See [Morph](docs/USER_GUIDE.md#morph) |
| **Shift** + push 14 | Loop page: record knob turns that play back in step with Reason (again: back). See [Loop](docs/USER_GUIDE.md#loop) |
| **Shift** + push 15 | Song page over the current device (again: back) |
| **Shift** + push 14 on the Song page | Pin it, so selecting a device doesn't take the E16 off it (again: unpin) |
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
docs/QUICKSTART.pdf           the picture guide for first-time users
docs/USER_GUIDE.md            how it works, the Song page, customizing, troubleshooting
docs/DEVICES.md               every device's pages, knob by knob
CHANGELOG.md, LICENSE
```

## Customizing

The map is a plain-text Reason `.remotemap` file: you can change which parameter a knob drives by editing it (keep the tab characters). See [Customizing](docs/USER_GUIDE.md#customizing) in the user guide for the rules, including how to make the rings brighter.

## Older version

Before 1.0, this repo held a different, simpler codec (v1.4, surface "OXI Instruments / OXI E16"): it switched the E16's own scenes by Program Change and needed a matching E16 scene for each device. It is kept in [legacy/v1.4](legacy/v1.4) and under the `v1.4` tag. You don't need it for this surface. If both are installed, only one may have "Use with Reason" on.

## Credits and license

Made by Simon Ho. Thanks to OXI Instruments for documenting the E16's Remote mode. Released under the [MIT license](LICENSE).

OXI E16 is a product of OXI Instruments. Reason and Rack Extension are trademarks of Reason Studios. Other device names belong to their makers.
