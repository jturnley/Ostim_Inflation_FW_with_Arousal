@echo off
:: =============================================================================
::  OStimInflationFW — Developer Checklist
::
::  Reference guide for the post-build verification steps needed after
::  changing the ESP, recompiling scripts, or installing to a new machine.
::  This file is a dev tool — end users following the README do not need it.
:: =============================================================================

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║   OStimInflationFW  Build Verification Checklist            ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

echo ─────────────────────────────────────────────────────────────
echo STEP 1 — Compile the Papyrus scripts
echo ─────────────────────────────────────────────────────────────
echo.
echo   Run: Tools\compile.bat
echo   (Edit the path variables at the top first if needed.)
echo.
echo   All 3 scripts should report SUCCESS:
echo     OStimInflationFWAlias
echo     OStimInflationFW
echo     OStimInflationFW_MCM
echo.

echo ─────────────────────────────────────────────────────────────
echo STEP 2 — Verify the ESP in xEdit
echo ─────────────────────────────────────────────────────────────
echo.
echo   Open xEdit, load OStimInflationFW.esp.
echo.
echo   Quest ^> OStimInflationFWQuest ^> DNAM
echo     "Start Game Enabled" must be checked (ticked).
echo.
echo   Quest ^> OStimInflationFWQuest ^> Aliases ^> PlayerRef ^> VMAD
echo     Script: OStimInflationFWAlias
echo     Property "Main" must point to OStimInflationFWQuest (not None).
echo.

echo ─────────────────────────────────────────────────────────────
echo STEP 3 — BodySlide rebuild
echo ─────────────────────────────────────────────────────────────
echo.
echo   Inflation Framework NG uses these BodySlide slider names:
echo     morphType 0 (Belly)          → slider: "Belly"
echo     morphType 1 (BellyMid)       → slider: "BigBelly"
echo     morphType 2 (BellyUnder)     → slider: "BellyUnder_v2"
echo     morphType 3 (BellyPregnancy) → slider: "PregnancyBelly"
echo     morphType 4 (Breasts)        → slider: "Breasts"
echo.
echo   In BodySlide:
echo     1. Select your active body preset
echo     2. Tick "Build Morphs"
echo     3. Click "Batch Build"
echo.

echo ─────────────────────────────────────────────────────────────
echo STEP 4 — In-game quest refresh (existing saves only)
echo ─────────────────────────────────────────────────────────────
echo.
echo   Open the Skyrim console and run:
echo     stopquest OStimInflationFWQuest
echo     startquest OStimInflationFWQuest
echo.
echo   To confirm it is running with debug output enabled:
echo     OStimInflationFWQuest.DebugMode = true
echo.
echo   Expected log lines after a scene + orgasm:
echo     [OStimInflationFW] Initialized v1.0
echo     [OStimInflationFW] SceneStart received - Thread 0 ...
echo     [OStimInflationFW] Vaginal orgasm -^> ActorName
echo     [OStimInflationFW] Queued deflation for ActorName
echo.

echo ─────────────────────────────────────────────────────────────
echo STEP 5 — Confirm deployed files
echo ─────────────────────────────────────────────────────────────
echo.
echo   Verify these files exist in your mod's folder:
echo     OStimInflationFW.esp
echo     Scripts\OStimInflationFW.pex
echo     Scripts\OStimInflationFWAlias.pex
echo     Scripts\OStimInflationFW_MCM.pex
echo     MCM\Config\OStimInflationFW\config.json
echo     MCM\Settings\OStimInflationFW.ini
echo.

pause
