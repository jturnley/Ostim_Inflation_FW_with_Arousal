@echo off
:: =============================================================================
::  OStimInflationFW — Papyrus Compilation Script
::
::  BEFORE RUNNING: update the six path variables below to match your setup.
::
::  COMPILER  — full path to PapyrusCompiler.exe from your Skyrim installation
::  FLAGS     — full path to TESV_Papyrus_Flags.flg
::              (typically in Skyrim\Data\Scripts\Source\ or provided by Nemesis)
::  PROJSRC   — full path to this repo's Data\Scripts\Source folder
::  STUBS     — full path to this repo's Tools\StubScripts folder
::              (contains stub headers for OStim, IFW, and Skyrim base types —
::               no separate OStim or IFW source install is required)
::  OUTDIR    — where compiled .pex files should be written
::              (set to your mod folder so MO2 picks them up automatically)
:: =============================================================================
setlocal

set COMPILER=D:\SteamLibrary\steamapps\common\Skyrim Special Edition\Papyrus Compiler\PapyrusCompiler.exe
set FLAGS=D:\Skyrim_MO2\mods\Project New Reign - Nemesis Unlimited Behavior Engine\Nemesis_Engine\Papyrus Compiler\scripts\TESV_Papyrus_Flags.flg
set PROJSRC=C:\Users\jturn\.Code\Ostim Stadalone Inflation Framework NG Plugin\Data\Scripts\Source
set STUBS=C:\Users\jturn\.Code\Ostim Stadalone Inflation Framework NG Plugin\Tools\StubScripts
set OUTDIR=D:\Skyrim_MO2\mods\OStim Inflation Framework NG\Scripts
set IMPORTS=%PROJSRC%;%STUBS%

if not exist "%OUTDIR%" mkdir "%OUTDIR%"

echo =========================================
echo  Compiling OStimInflationFWAlias.psc
echo =========================================
"%COMPILER%" "%PROJSRC%\OStimInflationFWAlias.psc" -f="%FLAGS%" -i="%IMPORTS%" -o="%OUTDIR%"
if %ERRORLEVEL%==0 (echo   SUCCESS) else (echo   FAILED [errorlevel %ERRORLEVEL%])

echo.
echo =========================================
echo  Compiling OStimInflationFW.psc
echo =========================================
"%COMPILER%" "%PROJSRC%\OStimInflationFW.psc" -f="%FLAGS%" -i="%IMPORTS%" -o="%OUTDIR%"
if %ERRORLEVEL%==0 (echo   SUCCESS) else (echo   FAILED [errorlevel %ERRORLEVEL%])

echo.
echo =========================================
echo  Compiling OStimInflationFW_MCM.psc
echo =========================================
"%COMPILER%" "%PROJSRC%\OStimInflationFW_MCM.psc" -f="%FLAGS%" -i="%IMPORTS%" -o="%OUTDIR%"
if %ERRORLEVEL%==0 (echo   SUCCESS) else (echo   FAILED [errorlevel %ERRORLEVEL%])

echo.
echo =========================================
echo  Output .pex files in mod folder:
echo =========================================
dir "%OUTDIR%\OStim*.pex" 2>nul
if errorlevel 1 echo   (none found)

echo.
echo =========================================
echo  Syncing config.json to mod folder
echo =========================================
set SRCCFG=C:\Users\jturn\.Code\Ostim Stadalone Inflation Framework NG Plugin\Data\MCM\Config\OStimInflationFW\config.json
set DSTCFG=D:\Skyrim_MO2\mods\OStim Inflation Framework NG\MCM\Config\OStimInflationFW\config.json
copy /y "%SRCCFG%" "%DSTCFG%" >nul && echo   config.json synced || echo   config.json sync FAILED

endlocal
pause
