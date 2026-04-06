ScriptName OStimInflationFWAlias extends ReferenceAlias
{Player reference alias for OStim Inflation FW.
Handles re-registration of events and restart of update loops on game load.}

OStimInflationFW Property Main Auto
{Reference to the main quest script. Set in Creation Kit.}

Event OnPlayerLoadGame()
    if Main
        Main.Maintenance()
    endif
EndEvent
