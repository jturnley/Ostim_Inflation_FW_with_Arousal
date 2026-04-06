ScriptName OStimInflationFW_MCM extends MCM_ConfigBase
{MCM Helper bridge for OStimInflationFW.
Reads all mod settings from the INI file and pushes them to the main quest script
whenever the MCM is initialized, opened, closed, or a setting is changed.}

OStimInflationFW Property Main Auto

Function ApplySettings()
    if !Main
        Form q = Game.GetFormFromFile(0x00000800, "OStimInflationFW.esp")
        Main = q as OStimInflationFW
    endif
    if !Main
        Debug.Trace("[OStimInflationFW_MCM] Main quest script not found on quest object.")
        return
    endif

    Main.Enabled                    = GetModSettingBool("bEnabled:General")
    Main.AffectPlayer               = GetModSettingBool("bAffectPlayer:General")
    Main.AffectNPC                  = GetModSettingBool("bAffectNPC:General")
    Main.DebugMode                  = GetModSettingBool("bDebugMode:General")

    Main.OrgasmInflation            = GetModSettingBool("bOrgasmInflation:Orgasm")
    Main.OrgRequireSchlong          = GetModSettingBool("bOrgRequireSchlong:Orgasm")
    Main.OrgBellyAmount             = GetModSettingFloat("fOrgBellyAmount:Orgasm")
    Main.OrgBellyMidAmount          = GetModSettingFloat("fOrgBellyMidAmount:Orgasm")
    Main.OrgBellyUnderAmount        = GetModSettingFloat("fOrgBellyUnderAmount:Orgasm")
    Main.OrgBellyPregnancyAmount    = GetModSettingFloat("fOrgBellyPregnancyAmount:Orgasm")

    Main.ArousalInflation           = GetModSettingBool("bArousalInflation:Arousal")
    Main.ArousalBreastMax           = GetModSettingFloat("fArousalBreastMax:Arousal")
    Main.ArousalNipplePerkinessMax  = GetModSettingFloat("fArousalNipplePerkinessMax:Arousal")
    Main.ArousalNipBGoneStart       = GetModSettingFloat("fArousalNipBGoneStart:Arousal")
    Main.ArousalNippleLengthMax     = GetModSettingFloat("fArousalNippleLengthMax:Arousal")
    Main.ArousalNipplePuffyMax      = GetModSettingFloat("fArousalNipplePuffyMax:Arousal")
    Main.SceneUpdateInterval        = GetModSettingFloat("fSceneUpdateInterval:Arousal")

    Main.ArousalLabiaPuffyMax       = GetModSettingFloat("fArousalLabiaPuffyMax:Genitals")
    Main.ArousalLabiaMorePuffyMax   = GetModSettingFloat("fArousalLabiaMorePuffyMax:Genitals")
    Main.ArousalLabiaProtrude1Max   = GetModSettingFloat("fArousalLabiaProtrude1Max:Genitals")
    Main.ArousalLabiaSpreadMax      = GetModSettingFloat("fArousalLabiaSpreadMax:Genitals")
    Main.ArousalClitMax             = GetModSettingFloat("fArousalClitMax:Genitals")
    Main.ArousalClitSwellMax        = GetModSettingFloat("fArousalClitSwellMax:Genitals")
    Main.ArousalLabiaBulgogiMax     = GetModSettingFloat("fArousalLabiaBulgogiMax:Genitals")
    Main.ArousalNeatStart           = GetModSettingFloat("fArousalNeatStart:Genitals")

    Main.DeflationEnabled           = GetModSettingBool("bDeflationEnabled:Deflation")
    Main.DeflationRate              = GetModSettingFloat("fDeflationRate:Deflation")
    Main.DeflationInterval          = GetModSettingFloat("fDeflationInterval:Deflation")
    Main.DeflationDelay             = GetModSettingFloat("fDeflationDelay:Deflation")
    Main.RapidDeflationTime         = GetModSettingFloat("fRapidDeflationTime:Deflation")
EndFunction

Event OnConfigInit()
    ApplySettings()
EndEvent

Event OnConfigOpen()
    ApplySettings()
EndEvent

Event OnConfigClose()
    ApplySettings()
EndEvent

Event OnSettingChange(string a_ID)
    ApplySettings()
EndEvent
