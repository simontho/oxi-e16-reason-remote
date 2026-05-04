# OXI E16 Remote Codec for Reason

Automatic scene switching between Reason devices using the [OXI Instruments E16](https://oxiinstruments.com/e16/) controller.

When you click a device in Reason's rack (giving it MIDI focus), the codec sends a MIDI Program Change to the E16, instantly switching it to the hardware scene pre-mapped for that instrument. Click SubTractor → E16 jumps to Scene 1. Click Thor → Scene 2. No button presses needed.

Each scene maps up to 127 rotary encoders across multiple pages, with LED ring feedback kept in sync with Reason's actual values. Encoder pushes are captured as buttons and mapped per scene.

---

## What's Included

| File | Purpose |
|---|---|
| `OXI_E16.luacodec` | Registers the controller with Reason |
| `OXI_E16.lua` | The Remote codec — scene switching logic and encoder feedback |
| `OXI_E16.remotemap` | Maps Reason device parameters to E16 encoders, per scene |

> **Note:** This codec handles the Reason ↔ E16 communication only. You also need a corresponding hardware scene configured on the E16 itself for each instrument. See [E16 Hardware Setup](#e16-hardware-setup).

---

## Device Scenes

All 16 scenes are pre-mapped. Each scene uses pages of 16 encoders — the E16 hardware scene for that instrument should match the page layout described below.

| Scene | Device | Manufacturer | Pages |
|---|---|---|---|
| 1 | SubTractor Analog Synthesizer | Propellerheads | P1: Amp ADSR / Filter / LFO+Osc / Macro · P2: Mod Env / Filter Env / Osc detail |
| 2 | Thor Polysonic Synthesizer | Propellerheads | P1: Amp ADSR / Filter 1 / LFO 1 / Macro · P2: Filter Env / Filters 2-3 / Delay / LFO 2 / Mod Env |
| 3 | Europa | Propellerhead Software | P1: Amp ADSR / Filter / LFO / Macro · P2: Osc 1-3 detail / LFO 2 / FX |
| 4 | Kong Drum Designer | Propellerheads | P1: Levels 1-16 · P2: Pans 1-16 · P3: Pitch Offsets 1-16 · P4: Send 1 Amounts 1-16 |
| 5 | Malstrom Graintable Synthesizer | Propellerheads | P1: Osc A / Filter A / Mod A / Macro · P2: Osc B / Filter B / Mod B / extras |
| 6 | Monotone | Propellerhead Software | P1: Amp ADSR / Filter / LFO / Macro · P2: Filter Env / Osc / FX |
| 7 | Macro Synthesizer | Presteign Sound Labs | P1: Env / Filter / Generators / Macro · P2: Mod + Velocity + Pitch |
| 8 | Dr. Octo Rex | Propellerheads | P1: Amp ADSR / Filter / LFO / Macro · P2: Loop selection + transpose + level |
| 9 | NN-XT Advanced Sampler | Propellerheads | P1: Amp env / Filter / Mod / Macro |
| 10 | Basimilus Iteritas Alter | Noise Engineering | P1: Env / Timbre / Pitch / Macro |
| 11 | EDS06s Drum Synth | Ochen K. | P1-P6: Ch 1-6 (Pitch / Env / Filter / Dist / Vol / FX per channel) |
| 12 | Alligator Filter Gate | Propellerheads | P1: Amp ADSR / HP+BP+LP Freq+Res / Output · P2: Filter Env / LFO / Env Amounts / FX |
| 13 | Ripley Space Delay | Propellerhead Software | P1: Delay / Space / Filter / Output · P2: LFO / Distortion / Digital / EQ |
| 14 | Combinator | Propellerheads | P1: Rotary 1-16 · P2: Rotary 17-32 · Buttons 1-16 pass through |
| 15 | Reason Main Mixer | Propellerheads | P1: Channel 1-16 Level · P2: Channel 1-16 Pan · Buttons 1-16: Channel Mute |
| 16 | BeatMap | Propellerhead Software | P1: Position / Densities / Rhythm / Nav · P2: Notes / Mirror Velocities |

Scenes 7, 10, 11, and 13 are Rack Extensions — you need those REs installed in Reason for those scenes to activate. Scenes 6, 3, 12, 13, and 16 are Propellerhead Software REs included with Reason.

---

## Requirements

- Reason 12+ (may work on earlier versions — untested)
- OXI Instruments E16 with firmware supporting PC receive
- macOS or Windows
- The following Rack Extensions for full scene coverage:
  - **Macro Synthesizer** (Presteign Sound Labs) — Scene 7
  - **Basimilus Iteritas Alter** (Noise Engineering) — Scene 10
  - **EDS06s Drum Synth** (Ochen K.) — Scene 11

---

## E16 Hardware Setup

The codec handles the Reason side — sending a Program Change to the E16 when device focus changes. But the E16 also needs hardware scenes configured that match what the remotemap expects.

### MIDI settings (required)

On the E16:
1. **Conf → MIDI → PC Channel = 8**
2. **PC receive port = USB1**
3. **Encoders: CC 1–127, MIDI Channel 1, Absolute mode** — CC numbers increment continuously across pages (Page 1 = CC 1–16, Page 2 = CC 17–32, Page 3 = CC 33–48, etc.)
4. **Encoder pushes: CC 64–79, MIDI Channel 2, Press & Release mode**
   - Button 1 = CC 64, Button 2 = CC 65, … Button 16 = CC 79

### Hardware scenes

Each of the 16 E16 hardware scenes should be configured with encoder CC numbers that increment continuously across pages:

- **Page 1** — encoders send CC 1–16 on MIDI channel 1
- **Page 2** — encoders send CC 17–32 on MIDI channel 1
- **Page 3** — encoders send CC 33–48 on MIDI channel 1
- And so on, up to Page 8 (CC 113–127 on the last encoder)

This maps directly to `Rotary 1–16` (page 1), `Rotary 17–32` (page 2), `Rotary 33–48` (page 3), etc. in the remotemap. The codec defines Rotary items for CC 1–127 continuously — there's no reset between pages.

For devices with only one page of mappings (NN-XT, Basimilus Iteritas Alter), only a single E16 scene page needs to be configured.

---

## Installation

### macOS

**Codec files** (`OXI_E16.luacodec` + `OXI_E16.lua`):
```
/Applications/Reason 13.app/Contents/Resources/Remote/DefaultCodecs/Lua Codecs/OXI Instruments
```



**Map file** (`OXI_E16.remotemap`):
```
/Applications/Reason 13.app/Contents/Resources/Remote/DefaultMaps
```

Create the `OXI Instruments` folder if it doesn't exist.

### Windows

**Codec files** (`OXI_E16.luacodec` + `OXI_E16.lua`):
```
C:\ProgramData\Propellerhead Software\Remote\Codecs\Lua Codecs\OXI Instruments\
```

**Map file** (`OXI_E16.remotemap`):
```
C:\ProgramData\Propellerhead Software\Remote\Maps\
```

### Add the controller in Reason

1. Open **Reason → Preferences → MIDI**
2. Click **+** to add a control surface
3. Select **Manufacturer: OXI Instruments**, **Model: OXI E16**
4. Set **In** to E16 USB Port 1
5. Set **Out** to E16 USB Port 1
6. Click **OK**

---

## How It Works

### Scene switching

Reason's Remote SDK uses a two-phase output mechanism:

1. **`remote_set_state(changed_items)`** — called by Reason when device focus changes. The codec detects which scene just became active and queues a pending Program Change number.
2. **`remote_deliver_midi()`** — called by Reason when it's ready to send MIDI. The codec sends the queued PC to the E16 on channel 8, then clears the queue.

### Timeline of a scene switch

```
t = 0ms    Device focus changes → PC queued, 750ms blackout starts
t = ~1ms   remote_deliver_midi sends PC to E16 on ch 8
t = 250ms  CC flush sent — E16 has switched scenes, CCs land
           in the new scene and update LED rings
t = 750ms  Blackout ends — encoder and button input resume
```

### The CC flood problem (and how it's solved)

When the E16 receives a PC and switches scenes, it immediately broadcasts all its stored encoder positions as CC messages on both ch 1 (encoders) and ch 2 (buttons). Without handling, this would overwrite Reason parameters with the E16's stored values.

Two mechanisms prevent this:

- **Input blackout** — `remote_process_midi` swallows all CC events on ch 1 and ch 2 for 750ms after a scene switch
- **Delayed CC flush** — After 250ms (enough time for the E16 to complete its scene switch), the codec sends Reason's current parameter values back to the E16 as CC messages, syncing the LED rings to match what's actually in Reason

### Ongoing LED feedback

Outside of scene switches, any parameter change from patch loads, automation, or GUI interaction is sent immediately as CC feedback to the E16, keeping LED rings in sync at all times.

---

## Item Layout (for remotemap authors)

The codec exposes three types of mappable items:

| Items | Names | CC | MIDI Ch | Direction |
|---|---|---|---|---|
| 127 rotaries | `Rotary 1` – `Rotary 127` | CC 1–127 | Ch 1 | In + Out |
| 16 buttons | `Button 1` – `Button 16` | CC 64–79 | Ch 2 | In only |
| 16 scene triggers | `Scene 1 PC` – `Scene 16 PC` | — | — | Out only |

In the remotemap, each scope uses any subset of `Rotary 1–127` and `Button 1–16` for its parameter mappings. `Rotary N` corresponds directly to CC N on MIDI channel 1 — `Rotary 17` is CC 17 (encoder 1 on E16 page 2), `Rotary 33` is CC 33 (encoder 1 on page 3), and so on. CC numbers increment continuously across pages with no reset.

---

## Customizing the Scene Assignments

To swap an instrument for a different one, or remap an existing scene's parameters, edit `OXI_E16.remotemap` in a plain text editor (VS Code is recommended — it preserves tab characters correctly).

### Step 1: Get exact device strings

In Reason, with the target device loaded and selected in the rack:

**File → Export Device Remote Info**

This saves a `.txt` file with the exact manufacturer name, model name, and all remotable parameter names. **These strings must be copied exactly** — capitalization and spacing matter.

### Step 2: Replace a scope block

Find the scene you want to change (e.g. `// SCENE 7`) and replace the `Scope` line and all its `Map` lines with the new device:

```
Scope	[Manufacturer]	[Model]
Map	Scene 7 PC		[any valid remotable on this device]
Map	Rotary 1		[Remotable Name]
Map	Rotary 2		[Remotable Name]
...
Map	Rotary 16		[Remotable Name]
Map	Button 1		[Remotable Name]
```

**Rules:**
- Field separators are **tab characters** — not spaces
- Each remotable name can only appear **once per scope** — duplicates cause a load error
- `Scene N PC` needs any valid remotable as a trigger; `Select Patch Delta` works for most native Reason devices
- Europa uses `Master Volume` as the trigger (it has no `Select Patch Delta`)
- Buttons are optional — omit `Button N` lines if the device has nothing useful to map there
- The scene number in the codec item name (`Scene 7 PC`) must match the scope's position — do not renumber them

### Step 3: Update the corresponding E16 hardware scene

If you're replacing a device, you'll also want to reconfigure that hardware scene on the E16 to match the new parameter layout.

### Step 4: Reload in Reason

Quit and relaunch Reason, or disable and re-enable the control surface in Preferences → MIDI.

---

## Troubleshooting

**E16 doesn't switch scenes when clicking a device**
- Confirm PC Channel = 8 and PC receive port = USB1 on the E16
- Confirm the Out port in Reason Preferences is set to E16 USB Port 1
- Confirm the device has a scope defined in the remotemap

**A Rack Extension device isn't triggering a scene switch**
- Confirm the RE is installed and the scope's manufacturer/model strings exactly match what Reason reports
- Use File → Export Device Remote Info with the RE selected to verify the exact strings

**Reason parameters jump to wrong values after a scene switch**
- The 750ms input blackout should handle the E16's CC flood
- If it's still happening, open an issue with your E16 firmware version

**LED rings don't match Reason's parameter values after switching scenes**
- The CC flush waits 250ms after the PC — there's a brief moment of mismatch by design
- If LED rings are permanently out of sync, open an issue with your Reason version and E16 firmware version

**Remotemap fails to load**
- A remotable name is wrong — use Export Device Remote Info to verify
- A remotable appears twice in the same scope — each must be unique
- Tab characters were converted to spaces — use VS Code, not TextEdit (rich text mode) or Word

**Encoder pushes aren't being recognized**
- Confirm encoder pushes are set to CC 64–79 on MIDI Channel 2, Press & Release mode on the E16
- Confirm the `Button N` items are mapped in the active scope in the remotemap

---

## Contributing

Pull requests welcome, especially alternative scene mappings or support for additional devices. If you add or change device scopes, please include the `.txt` file from Export Device Remote Info so others can verify the strings.

Please open an issue before making changes to the `.lua` or `.luacodec` files — the codec logic is stable and changes need careful testing.

---

## License

MIT — free to use, modify, and distribute. See `LICENSE` for details.
