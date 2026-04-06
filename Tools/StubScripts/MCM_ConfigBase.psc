ScriptName MCM_ConfigBase extends Quest

bool Function GetModSettingBool(string a_ID)
	return false
EndFunction

int Function GetModSettingInt(string a_ID)
	return 0
EndFunction

float Function GetModSettingFloat(string a_ID)
	return 0.0
EndFunction

string Function GetModSettingString(string a_ID)
	return ""
EndFunction

Function SetModSettingBool(string a_ID, bool a_Value)
EndFunction

Function SetModSettingInt(string a_ID, int a_Value)
EndFunction

Function SetModSettingFloat(string a_ID, float a_Value)
EndFunction

Function SetModSettingString(string a_ID, string a_Value)
EndFunction

Function ForcePageReset()
EndFunction

Function RefreshMenu()
EndFunction

Event OnConfigInit()
EndEvent

Event OnConfigOpen()
EndEvent

Event OnConfigClose()
EndEvent

Event OnSettingChange(string a_ID)
EndEvent
