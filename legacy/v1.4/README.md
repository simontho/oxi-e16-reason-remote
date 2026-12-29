> **Legacy:** this is codec v1.4, kept for reference. The current surface is OXI E16 Remote 1.0, at the top of this repo; it needs no E16 scenes.

# OXI E16 Remote Codec for Reason
 
Automatic scene switching for Reason using the [OXI Instruments E16](https://oxiinstruments.com/e16/) controller. When you click a device in Reason's rack, the codec sends a Program Change to the E16 — no button presses needed. Each scene maps up to 127 encoders across multiple pages with full LED ring feedback.
 
## What's Included

| File | Purpose |
|---|---|
| `OXI_E16.luacodec` | Registers the controller with Reason |
| `OXI_E16.lua` | The Remote codec — scene switching logic and encoder feedback |
| `OXI_E16.remotemap` | Maps Reason device parameters to E16 encoders, per scene |

> **Note:** This codec handles the Reason ↔ E16 communication only. You also need a corresponding hardware scene configured on the E16 itself for each instrument. See [E16 Hardware Setup](#e16-hardware-setup).
 
---
 
## Device Scenes
 
| Scene | Device | Pages |
|---|---|---|
| 1 | SubTractor Analog Synthesizer | P1: Amp ADSR / Filter / LFO · P2: Mod Env / Filter Env / Osc detail |
| 2 | Thor Polysonic Synthesizer | P1: Amp ADSR / Filter 1 / LFO · P2: Filter Env / Filters 2-3 / Delay / LFO 2 |
| 3 | Europa | P1: Amp ADSR / Filter / LFO · P2: Osc 1-3 / LFO 2 / FX |
| 4 | Kong Drum Designer | P1: Levels · P2: Pans · P3: Pitch Offsets · P4: Send Amounts |
| 5 | Malstrom Graintable Synthesizer | P1: Osc A / Filter A / Mod A · P2: Osc B / Filter B / Mod B |
| 6 | Monotone | P1: Amp ADSR / Filter / LFO · P2: Filter Env / Osc / FX |
| 7 | Macro Synthesizer *(Presteign Sound Labs)* | P1: Env / Filter / Generators · P2: Mod / Velocity / Pitch |
| 8 | Dr. Octo Rex | P1: Amp ADSR / Filter / LFO · P2: Loop select / transpose |
| 9 | NN-XT Advanced Sampler | P1: Amp env / Filter / Mod |
| 10 | Basimilus Iteritas Alter *(Noise Engineering)* | P1: Env / Timbre / Pitch |
| 11 | EDS06s Drum Synth *(Ochen K.)* | P1–P6: one page per channel |
| 12 | Alligator Filter Gate | P1: Amp / HP+BP+LP · P2: Filter Env / LFO / FX |
| 13 | Ripley Space Delay | P1: Delay / Space / Filter · P2: LFO / Dist / EQ |
| 14 | Combinator | P1: Rotary 1–16 · P2: Rotary 17–32 · Buttons pass through |
| 15 | Reason Main Mixer | P1: Ch 1–16 Level · P2: Ch 1–16 Pan · Buttons: Mute |
| 16 | BeatMap | P1: Position / Densities / Rhythm · P2: Notes / Velocities |
 
Scenes marked with a developer name in italics are third-party Rack Extensions — you'll need those installed in Reason for those scenes to activate.
 
---
 
## Requirements
 
- Reason 12+
- OXI E16 with PC receive firmware support
- macOS or Windows
- Third-party REs: **Macro Synthesizer**, **Basimilus Iteritas Alter**, **EDS06s Drum Synth** (for scenes 7, 10, 11)
---
 
## E16 Setup
 
### MIDI settings
 
On the E16:
1. **Conf → MIDI → PC Channel = 8**
2. **PC receive port = USB1**

### Loading scene files
 
Pre-configured `.oxie16` files are included — load them using the [OXI App](https://oxiinstruments.com) (free download).
 
1. Open the OXI App and connect the E16 via USB
2. Click **Select a storage directory** and point it to your downloaded scene files
3. Go to the **Scenes** tab → drag each file from **On Computer** to the matching slot in **On Device** (Subtractor → S.1, Thor → S.2, etc.)
4. Restart the E16 if scenes don't appear immediately

**Encoders: CC 1–127, MIDI Ch 1, Absolute** — CCs increment across pages (Page 1 = CC 1–16, Page 2 = CC 17–32, etc.)
**Encoder pushes: CC 64–79, MIDI Ch 2, Press & Release** (Button 1 = CC 64 … Button 16 = CC 79)
 
---
 
## Reason Installation
 
**macOS** — copy codec files (`OXI_E16.luacodec` + `OXI_E16.lua`) to:
```
/Applications/Reason 13.app/Contents/Resources/Remote/DefaultCodecs/Lua Codecs/OXI Instruments
```
Copy `OXI_E16.remotemap` to:
```
/Applications/Reason 13.app/Contents/Resources/Remote/DefaultMaps
```
 
**Windows** — same files go to:
```
C:\ProgramData\Propellerhead Software\Remote\Codecs\Lua Codecs\OXI Instruments\
C:\ProgramData\Propellerhead Software\Remote\Maps\
```
 
Then in **Reason → Preferences → MIDI**: add a control surface, select **OXI Instruments / OXI E16**, set both In and Out to E16 USB Port 1.
 
---
 
## Customizing Scenes
 
To swap a device or remap parameters, edit `OXI_E16.remotemap` in VS Code (preserves tab characters). Each scope block looks like:
 
```
Scope	[Manufacturer]	[Model]
Map	Scene N PC		[any valid remotable]
Map	Rotary 1		[Remotable Name]
...
Map	Button 1		[Remotable Name]
```
 
Get exact manufacturer/model/remotable strings from **File → Export Device Remote Info** in Reason (select the device first). Key rules: separators are tabs not spaces, each remotable can only appear once per scope, `Select Patch Delta` works as the Scene PC trigger for most devices (Europa uses `Master Volume`).
 
After editing, reload by restarting Reason or toggling the control surface in Preferences → MIDI.
 
---
 
## Troubleshooting
 
**E16 doesn't switch scenes** — confirm PC Channel = 8, PC port = USB1 on the E16, and Out port = USB Port 1 in Reason Preferences.
 
**RE scene doesn't trigger** — use Export Device Remote Info to verify the exact manufacturer/model strings in the remotemap.
 
**Parameters jump after scene switch** — the 750ms input blackout handles the E16's CC flood; if still happening, open an issue with your firmware version.
 
**LED rings out of sync** — brief mismatch after a switch is normal (250ms by design); permanent mismatch, open an issue.
 
**Remotemap won't load** — check for duplicate remotable names in a scope, wrong string capitalization, or spaces instead of tabs.
 
---
 
## Contributing
 
PRs welcome for new device mappings. Include the `.txt` from Export Device Remote Info with any scope changes. Open an issue before modifying `.lua` or `.luacodec` — the codec logic is stable.
 
## License
 
MIT — see `LICENSE`.
