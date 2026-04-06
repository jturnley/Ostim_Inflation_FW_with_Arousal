# OStim Inflation Framework NG

A Skyrim SE/AE plugin that bridges [OStim Standalone](https://www.nexusmods.com/skyrimspecialedition/mods/40725) with [Morph Inflation Framework NG](https://www.nexusmods.com/skyrimspecialedition/mods/99189), applying dynamic body morph effects during and after OStim scenes. Belly inflation accumulates on orgasm, arousal-driven morphs scale with excitement, and everything deflates gradually after scenes end.

---

## Contents

- [Features](#features)
- [Requirements](#requirements)
- [Compatibility](#compatibility)
- [Installation](#installation)
- [MCM Settings Reference](#mcm-settings-reference)
- [Console Commands](#console-commands)
- [Building from Source](#building-from-source)
- [Troubleshooting](#troubleshooting)
- [Known Issues](#known-issues)
- [FAQ](#faq)
- [Credits](#credits)
- [License](#license)

---

## Features

### Orgasm Belly Inflation
When a penetrating actor orgasms during a vaginal, anal, or oral scene, the receiving actor's belly inflates across four morph channels simultaneously:

| Morph Channel | Default Per Orgasm | BodySlide Slider |
|---|---|---|
| Belly | +0.12 | `Belly` |
| BellyMid | +0.08 | `BigBelly` |
| BellyUnder | +0.04 | `BellyUnder_v2` |
| BellyPregnancy | +0.04 | `PregnancyBelly` |

Multiple orgasms in a single scene stack. An optional **Require Schlong** toggle restricts inflation to scenes where the penetrating actor uses a schlong-equipped body.

### Arousal-Based Morphs
During scenes, body morphs scale continuously with each actor's OStim excitement level (0–100%). All arousal morphs are fully removed when the scene ends.

**Breasts (all bodies)**
- Size scales from 0% → `ArousalBreastMax` as excitement rises

**Nipples (CBBE / 3BA / GT Softbody)**
- Perkiness, length, and puffiness all increase with arousal
- *NipBGone* starts at a configurable value at scene entry and fades to fully visible at peak excitement (3BA only)

**Labia & Genitals (3BA / GT Softbody)**
- Puffiness, extra puffiness, protrusion, spread, clitoris, clit swell, and bulgogi all scale with arousal
- *LabiaNeat* starts closed at scene entry and opens progressively as arousal rises

### Post-Scene Deflation
Orgasm belly inflation deflates gradually after scenes end:
- Configurable start **delay** (default 60 s)
- Configurable per-tick **rate** (default 0.01) and **interval** (default 30 s)

### Mid-Scene Deflation
If a penetration action stops mid-scene (e.g. position change), belly inflation rapidly deflates back to zero over a configurable window (default 10 s) rather than persisting until scene end.

### Multi-Scene Support
Handles up to 20 concurrent OStim threads. Player and NPC inflation can be toggled separately.

### MCM Integration
All settings are adjustable in-game via MCM Helper (optional). Without MCM Helper the mod uses compiled-in defaults, which can also be changed via the Skyrim console.

---

## Requirements

| Requirement | Notes |
|---|---|
| Skyrim Special Edition or Anniversary Edition | LE / VR not supported |
| [SKSE64](https://skse.silverlock.org/) | Latest version for your Skyrim build |
| [OStim Standalone](https://www.nexusmods.com/skyrimspecialedition/mods/40725) | v7.0 or later |
| [Morph Inflation Framework NG](https://www.nexusmods.com/skyrimspecialedition/mods/99189) | All its own dependencies (SKSE, SKEE/RaceMenu) |
| BodySlide-compatible body | CBBE, 3BA, or GT Softbody — **built with Build Morphs enabled** |
| [MCM Helper](https://www.nexusmods.com/skyrimspecialedition/mods/53000) | Optional — required for in-game MCM |

> **Critical:** BodySlide output must be built with **Build Morphs** checked. Without the `.tri` morph file alongside your body NIF, all morph calls execute silently with no visible effect.

---

## Compatibility

| Game Version | Status |
|---|---|
| Skyrim SE (1.5.x) | Supported |
| Skyrim AE (1.6.x) | Supported |
| Skyrim LE (Classic) | Not supported |
| Skyrim VR | Not tested / not supported |

This mod does not edit any vanilla records. Load order position does not matter as long as OStim and Inflation Framework NG are present.

### Body Morph Compatibility

| Feature | CBBE | 3BA | GT Softbody |
|---|---|---|---|
| Belly inflation (all 4 channels) | ✓ | ✓ | ✓ |
| Breast arousal inflation | ✓ | ✓ | ✓ |
| Nipple perkiness / length / puffiness | ✓ | ✓ | ✓ |
| NipBGone (fade-in at scene start) | | ✓ | |
| Labia puffiness / protrusion / spread | | ✓ | ✓ |
| Clitoris / clit swell / bulgogi | | ✓ | ✓ |
| LabiaNeat (closed → open with arousal) | | ✓ | ✓ |

Arousal morphs for labia and nipples that are absent from your body type have no effect — they are simply skipped.

---

## Installation

### Mod Manager (Recommended)

1. Install all [Requirements](#requirements) first.
2. Install this mod with your preferred mod manager (MO2, Vortex, etc.).
3. Enable `OStimInflationFW.esp` in your load order.
4. Launch the game. The quest starts automatically.

### Manual

1. Install all requirements.
2. Copy the `Data` folder into your Skyrim installation directory, merging with the existing `Data` folder.
3. Enable `OStimInflationFW.esp` in your load order.

### First-Time Setup (Existing Save)

If installing on an existing save, force the quest to restart so scripts initialize cleanly:

```
stopquest OStimInflationFWQuest
startquest OStimInflationFWQuest
```

New games start automatically with no action needed.

---

## MCM Settings Reference

Open **OStim Inflation FW** in the MCM. Settings take effect immediately on change.

### General

| Setting | Default | Description |
|---|---|---|
| Enabled | On | Master toggle — disables all effects when off |
| Affect Player | On | Apply inflation to the player character |
| Affect NPCs | On | Apply inflation to non-player actors |
| Debug Mode | Off | Write detailed trace output to the Papyrus log |

### Orgasm

| Setting | Default | Description |
|---|---|---|
| Enable Orgasm Inflation | On | Inflate belly when the penetrating actor orgasms |
| Require Schlong | On | Only apply if the penetrating actor has a schlong |
| Belly | 0.12 | Belly morph added per orgasm received |
| Belly (Mid) | 0.08 | Mid-belly morph added per orgasm |
| Belly (Under) | 0.04 | Lower belly morph added per orgasm |
| Belly (Pregnancy Shape) | 0.04 | Rounded pregnancy-shape morph added per orgasm |

### Arousal

| Setting | Default | Description |
|---|---|---|
| Enable Arousal Inflation | On | Scale body morphs with excitement during scenes |
| Update Interval | 5 s | Seconds between arousal morph updates |
| Max Breast Inflation | 0.05 | Peak breast size increase at 100% excitement |
| Max Nipple Perkiness | 0.50 | Peak `NipplePerkiness` at 100% excitement |
| Max Nipple Length | 0.30 | Peak `NippleLength` at 100% excitement |
| Max Nipple Puffiness | 0.30 | Peak `NipplePuffy_v2` at 100% excitement |
| Nipples Gone (Start) | 0.50 | `NipBGone` value at scene entry; fades to 0 at max excitement (3BA only) |

### Genitals

| Setting | Default | Description |
|---|---|---|
| Max Labia Puffiness | 0.50 | Peak `Labiapuffyness` at 100% excitement |
| Max Labia Puffiness (Extra) | 0.30 | Peak `LabiaMorePuffyness_v2` at 100% excitement |
| Max Labia Protrusion | 0.30 | Peak `Labiaprotrude` at 100% excitement |
| Max Labia Spread | 0.30 | Peak `Labiaspread` at 100% excitement |
| Max Clitoris | 0.30 | Peak `Clit` at 100% excitement |
| Max Clit Swell | 0.30 | Peak `ClitSwell_v2` at 100% excitement |
| Max Labia Bulgogi | 0.30 | Peak `LabiaBulgogi_v2` at 100% excitement |
| Genitals Open/Closed (Start) | 0.90 | `LabiaNeat_v2` value at scene entry; drops to 0 as arousal rises |

### Deflation

| Setting | Default | Description |
|---|---|---|
| Enable Deflation | On | Gradually remove belly inflation after scenes end |
| Deflation Rate | 0.01 | Amount removed from each morph per tick |
| Deflation Interval | 30 s | Seconds between deflation ticks |
| Deflation Delay | 60 s | Seconds after scene end before deflation begins |
| Rapid Deflation Time | 10 s | Seconds to deflate belly when penetration stops mid-scene |

---

## Console Commands

If MCM Helper is not installed, settings can be read or changed from the in-game console.

```
; Get a reference to the quest script
set temp to OStimInflationFWQuest

; Read a value
temp.OrgBellyAmount

; Write values
temp.Enabled = 1
temp.OrgBellyAmount = 0.20
temp.ArousalBreastMax = 0.08
temp.DeflationRate = 0.02
temp.DeflationDelay = 30.0
```

**Emergency reset** — immediately removes all tracked inflation from all actors:

```
OStimInflationFWQuest.ResetAllInflation()
```

Use this if inflation persists after a scene ends unexpectedly.

**Restart the quest** (for troubleshooting or after updating):

```
stopquest OStimInflationFWQuest
startquest OStimInflationFWQuest
```

---

## Building from Source

The source repository contains everything needed to rebuild the mod from scratch. This section is for developers and advanced users only.

### Repository Layout

```
Data/
  MCM/Config/OStimInflationFW/config.json   MCM page definitions
  MCM/Settings/OStimInflationFW.ini         Default MCM values
  Scripts/Source/
    OStimInflationFW.psc                    Main quest script
    OStimInflationFWAlias.psc               Player alias (game-load handler)
    OStimInflationFW_MCM.psc               MCM bridge script
Tools/
  CreateOStimInflationFWPlugin.pas          SSEEdit script — generates the ESP
  compile.bat                              Papyrus compiler batch script
  manual_steps.bat                         Post-patch developer checklist (personal use)
  PapyrusImport/                           Reference copies of dependency scripts (not shipped)
  StubScripts/                             Minimal stubs used during compilation
README.md
CHANGELOG.md
```

`Tools/PapyrusImport/` and `Tools/StubScripts/` are not distributed with the mod — they exist only to support compilation.

### Step 1 — Generate the ESP with SSEEdit

1. Copy `Tools/CreateOStimInflationFWPlugin.pas` into your SSEEdit `Edit Scripts` folder.
2. Open SSEEdit and load at minimum: `Skyrim.esm` and `OStim.esp`.
3. **Tools → Apply Script** → select `CreateOStimInflationFWPlugin`.
4. Check the Messages tab. Note the Quest FormID printed (normally `0x800`).
5. Close SSEEdit and save when prompted.
6. Copy the generated `OStimInflationFW.esp` from the SSEEdit output folder into your mod's `Data` folder (or MO2 mod folder).

> If the FormID is not `0x800`, open `Data/MCM/Config/OStimInflationFW/config.json` and replace every `"0x800"` with the printed value.

> If the alias script could not be auto-attached (SSEEdit prints an ACTION REQUIRED note), manually attach `OStimInflationFWAlias` to the `PlayerRef` alias in xEdit after the script runs.

### Step 2 — Compile the Papyrus Scripts

Edit `Tools/compile.bat` and update the path variables at the top to match your setup:

```bat
set COMPILER=<path to PapyrusCompiler.exe>
set FLAGS=<path to TESV_Papyrus_Flags.flg>
set PROJSRC=<path to this repo>\Data\Scripts\Source
set STUBS=<path to this repo>\Tools\StubScripts
set OUTDIR=<path to your mod folder>\Scripts
```

Then run `compile.bat`. All three scripts should report `SUCCESS`. The compiled `.pex` files are written directly to `OUTDIR`.

**Import path requirements:**

| Path | Purpose |
|---|---|
| `Data/Scripts/Source` | This mod's own `.psc` files |
| `Tools/StubScripts` | Minimal stubs for `Quest`, `Actor`, `MCM_ConfigBase`, OStim, and IFW types |

The stub scripts in `Tools/StubScripts/` provide just enough type information for the compiler to resolve all dependencies without needing the full CK source tree or any external source folders.

### Step 3 — Deploy MCM Config (if not using compile.bat)

Copy `Data/MCM/Config/OStimInflationFW/config.json` and `Data/MCM/Settings/OStimInflationFW.ini` into your mod folder under the same relative paths. `compile.bat` does this automatically.

---

## Troubleshooting

**No visible inflation effects**
- Confirm OStim Standalone and Morph Inflation Framework NG are both installed and active.
- Rebuild your body in BodySlide with **Build Morphs** checked. The morph `.tri` file must be present next to the body NIF.
- Enable **Debug Mode** in the MCM (or via console: `OStimInflationFWQuest.DebugMode = 1`) and check `Documents\My Games\Skyrim Special Edition\Logs\Script\Papyrus.0.log` for `[OStimInflationFW]` lines. You should see `SceneStart received`, `Orgasm received`, and `Vaginal/Anal/Oral orgasm ->` lines.

**Belly inflation works but is not visible**
- The four belly morph channels (`Belly`, `BigBelly`, `BellyUnder_v2`, `PregnancyBelly`) must be present in your built body output. If your body preset does not include these sliders, the calls succeed silently with no visual change. Use a preset that includes belly morphs (e.g. any pregnancy-compatible preset).

**Arousal morphs (nipples/labia) have no effect**
- Check the [Body Morph Compatibility](#body-morph-compatibility) table. Labia morphs require 3BA or GT Softbody. CBBE (non-3BA) does not have those sliders.
- Confirm **Enable Arousal Inflation** is on and **Update Interval** is not set extremely high.

**Inflation persists after a scene ends**
- Verify **Enable Deflation** is on and **Deflation Delay** is not set to an unreasonably large value.
- Use the emergency reset: `OStimInflationFWQuest.ResetAllInflation()`

**MCM does not appear**
- Verify MCM Helper v1.3 or later is installed and active.
- The MCM page is registered automatically. If it still doesn't appear, try saving and reloading.

**Compile errors in `compile.bat`**
- Verify all path variables at the top of `compile.bat` point to existing locations.
- Ensure `Tools/StubScripts/` is complete (all `.psc` stubs are present in the repo).
- If a stub is missing a type needed by your OStim or IFW version, add a minimal stub matching the class name.

---

## Known Issues

- **Script load lag on first scene**: On the very first OStim scene after a cold start, Papyrus may take a frame or two to fire the registered events. This is normal engine behavior and resolves on its own.
- **Alias script not auto-attached by SSEEdit**: Some SSEEdit builds (notably 4.1.5f) cannot write the alias script through the high-level Aliases API. The ESP creation script detects this and prints manual attachment instructions. See [Step 1](#step-1--generate-the-esp-with-ssedit).
- **Up to 20 concurrent OStim threads supported**: Arrays are capped at 20 entries each. In practice OStim itself limits concurrent threads well below this.

---

## FAQ

**Does this require a new game?**
No. Install on an existing save. Run `stopquest OStimInflationFWQuest` then `startquest OStimInflationFWQuest` in the console to initialize cleanly.

**Does uninstalling mid-save cause problems?**
Remove the mod between sessions (not while a scene is active). Run `OStimInflationFWQuest.ResetAllInflation()` before uninstalling to clear any tracked morph state. Then remove the `.esp` and scripts and save.

**Do labia/nipple morphs persist after a scene?**
No. All arousal morphs (nipple, labia, breast) are removed immediately when a scene ends. Only orgasm belly inflation persists and deflates gradually.

**Can I disable belly inflation and keep only nipple/labia effects?**
Yes — set **Orgasm Belly** amounts to `0` in the MCM Orgasm page, or toggle off **Enable Orgasm Inflation**.

**What if I don't want the schlong requirement?**
Turn off **Require Schlong** in the MCM Orgasm page. Any orgasm during penetration will then trigger belly inflation regardless of the penetrating actor's body type.

**Can I adjust the morph names to match a custom body?**
The morph names are exposed as script properties but are not currently surfaced in the MCM. Set them via the console:
```
OStimInflationFWQuest.NipplePerkinessName = "MyCustomMorph"
```

---

## Credits

- **VersuchDrei and OStimNG Team** — [OStim Standalone](https://www.nexusmods.com/skyrimspecialedition/mods/40725)
- **Acook1e** — [Morph Inflation Framework NG](https://www.nexusmods.com/skyrimspecialedition/mods/99189)
- **Parapets** — [MCM Helper](https://www.nexusmods.com/skyrimspecialedition/mods/53000)

---

## License

GPL-3.0 — matching OStim Standalone's license.
See [LICENSE](LICENSE) for the full text.
