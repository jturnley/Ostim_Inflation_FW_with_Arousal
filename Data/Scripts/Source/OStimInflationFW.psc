ScriptName OStimInflationFW extends Quest
{Integrates OStimNG with Inflation Framework NG.
Applies body morph inflation effects during and after OStim scenes
based on scene actions, arousal levels, and orgasm events.}

; ========================================================================
;  CONFIGURABLE SETTINGS
; ========================================================================

; --- General ---
bool Property Enabled = true Auto
bool Property AffectPlayer = true Auto
bool Property AffectNPC = true Auto
bool Property DebugMode = false Auto

; --- Orgasm / Cum Inflation ---
bool Property OrgasmInflation = true Auto
float Property OrgBellyAmount = 0.12 Auto
float Property OrgBellyMidAmount = 0.08 Auto
float Property OrgBellyUnderAmount = 0.04 Auto
float Property OrgBellyPregnancyAmount = 0.04 Auto
bool Property OrgRequireSchlong = true Auto

; --- Arousal Inflation (during scenes, removed at scene end) ---
bool Property ArousalInflation = true Auto
float Property ArousalBreastMax = 0.05 Auto
; --- Extra Nipple Morphs — GT Softbody (arousal, removed at scene end) ---
float Property ArousalNipplePerkinessMax = 0.50 Auto
string Property NipplePerkinessName = "NipplePerkiness" Auto
float Property ArousalNippleLengthMax = 0.30 Auto
string Property NippleLengthName = "NippleLength" Auto
float Property ArousalNipplePuffyMax = 0.30 Auto
string Property NipplePuffyName = "NipplePuffy_v2" Auto

; --- Labia Morphs — GT Softbody (arousal, removed at scene end) ---
float Property ArousalLabiaPuffyMax = 0.50 Auto
string Property LabiaPuffyMorphName = "Labiapuffyness" Auto
float Property ArousalLabiaMorePuffyMax = 0.30 Auto
string Property LabiaMorePuffyMorphName = "LabiaMorePuffyness_v2" Auto
float Property ArousalLabiaProtrude1Max = 0.30 Auto
string Property LabiaProtrude1MorphName = "Labiaprotrude" Auto
float Property ArousalLabiaSpreadMax = 0.30 Auto
string Property LabiaSpreadMorphName = "Labiaspread" Auto
float Property ArousalClitMax = 0.30 Auto
string Property ClitMorphName = "Clit" Auto
float Property ArousalClitSwellMax = 0.30 Auto
string Property ClitSwellMorphName = "ClitSwell_v2" Auto
float Property ArousalLabiaBulgogiMax = 0.5 Auto
string Property LabiaBulgogiMorphName = "LabiaBulgogi_v2" Auto
float Property ArousalNipBGoneStart = 0.5 Auto
string Property NipBGoneMorphName = "NipBGone" Auto
float Property ArousalNeatStart = 0.9 Auto
string Property NeatMorphName = "LabiaNeat_v2" Auto

float Property SceneUpdateInterval = 5.0 Auto

; --- IFW morph-type constants (mirrors InflationFrameworkNative AutoReadOnly props) ---
; Accessed as bare names (self.kMorphXxx) to satisfy the Papyrus compiler.
int Property kMorphBelly          = 0 AutoReadOnly
int Property kMorphBellyMid       = 1 AutoReadOnly
int Property kMorphBellyUnder     = 2 AutoReadOnly
int Property kMorphBellyPregnancy = 3 AutoReadOnly
int Property kMorphBreasts        = 4 AutoReadOnly

; --- Deflation (gradual removal of orgasm inflation post-scene) ---
bool Property DeflationEnabled = true Auto
float Property DeflationRate = 0.01 Auto
float Property DeflationInterval = 30.0 Auto
float Property DeflationDelay = 60.0 Auto
float Property RapidDeflationTime = 10.0 Auto

; ========================================================================
;  INTERNAL STATE
; ========================================================================

; Scene tracking — parallel arrays, max 20 actors
Actor[]  _scActor
float[]  _scBreasts           ; arousal breast size contribution
float[]  _scNipplePerkiness   ; arousal nipple perkiness contribution
float[]  _scNippleLength      ; arousal nipple length contribution
float[]  _scNipplePuffy       ; arousal nipple puffiness contribution
float[]  _scLabiaPuffy        ; arousal labia puffiness contribution
float[]  _scLabiaMorePuffy    ; arousal extra labia puffiness contribution
float[]  _scLabiaProtrude     ; arousal labia protrusion contribution
float[]  _scLabiaSpread       ; arousal labia spread contribution
float[]  _scClit              ; arousal clitoris size contribution
float[]  _scClitSwell         ; arousal clit swell contribution
float[]  _scLabiaBulgogi      ; arousal labia bulgogi contribution
float[]  _scNipBGone          ; arousal NipBGone contribution (inverted — drops toward 0)
float[]  _scNeat              ; arousal LabiaNeat contribution (inverted — drops toward 0)
float[]  _scBelly             ; accumulated orgasm belly inflation
float[]  _scBellyMid          ; accumulated orgasm mid-belly inflation
float[]  _scBellyUnder        ; accumulated orgasm lower-belly inflation
float[]  _scBellyPregnancy    ; accumulated orgasm pregnancy-belly inflation
int      _scCount = 0

; Deflation tracking — parallel arrays, max 20 actors
Actor[]  _dfActor
float[]  _dfBelly
float[]  _dfBellyMid
float[]  _dfBellyUnder
float[]  _dfBellyPregnancy
float[]  _dfTime
int      _dfCount = 0

bool     _updating = false
bool     _inflationAvailable = false

; ========================================================================
;  INITIALIZATION
; ========================================================================

Event OnInit()
    InitArrays()
    CheckDependencies()
    RegisterOStimEvents()
    Log("Initialized v1.0")
EndEvent

Function Maintenance()
    {Called on game load by the alias script. Re-registers OStim events and restarts any active
    update loop. Resets deflation timers to "now" so accumulated load time is not counted.}
    if !_scActor
        InitArrays()
    endif
    CheckDependencies()
    RegisterOStimEvents()
    _updating = false
    if _scCount > 0 || _dfCount > 0
        float now = Utility.GetCurrentRealTime()
        int i = 0
        while i < _dfCount
            _dfTime[i] = now
            i += 1
        endwhile
        StartUpdateLoop()
    endif
    Log("Maintenance complete")
EndFunction

Function InitArrays()
    {Allocates fresh tracking arrays for both scene and deflation state and resets all counters.}
    _scActor             = new Actor[20]
    _scBreasts           = new float[20]
    _scNipplePerkiness   = new float[20]
    _scNippleLength      = new float[20]
    _scNipplePuffy       = new float[20]
    _scLabiaPuffy        = new float[20]
    _scLabiaMorePuffy    = new float[20]
    _scLabiaProtrude     = new float[20]
    _scLabiaSpread       = new float[20]
    _scClit              = new float[20]
    _scClitSwell         = new float[20]
    _scLabiaBulgogi      = new float[20]
    _scNipBGone          = new float[20]
    _scNeat              = new float[20]
    _scBelly             = new float[20]
    _scBellyMid          = new float[20]
    _scBellyUnder        = new float[20]
    _scBellyPregnancy    = new float[20]

    _dfActor          = new Actor[20]
    _dfBelly          = new float[20]
    _dfBellyMid       = new float[20]
    _dfBellyUnder     = new float[20]
    _dfBellyPregnancy = new float[20]
    _dfTime           = new float[20]

    _scCount = 0
    _dfCount = 0
EndFunction

Function CheckDependencies()
    {Calls the InflationFrameworkNative API version check and stores the result in _inflationAvailable.
    If IFW is absent, a warning is traced and all inflation events will be silently skipped.}
    _inflationAvailable = (InflationFrameworkNative.GetAPIVersion() > 0)
    if !_inflationAvailable
        Debug.Trace("[OStimInflationFW] WARNING: Inflation Framework NG not detected!")
    endif
EndFunction

Function RegisterOStimEvents()
    {Unregisters all mod events then re-registers the three OStim mod events handled by this script.}
    UnregisterForAllModEvents()
    RegisterForModEvent("ostim_start",   "OnOStimSceneStart")
    RegisterForModEvent("ostim_end",     "OnOStimSceneEnd")
    RegisterForModEvent("ostim_orgasm",  "OnOStimOrgasm")
    LogDebug("Registered for OStim events")
EndFunction

; ========================================================================
;  OSTIM EVENT HANDLERS
; ========================================================================

Event OnOStimSceneStart(string eventName, string strArg, float numArg, Form sender)
    ; ostim_start fires for the player thread; resolve thread ID from sender when possible.
    int threadID = 0
    Actor senderActor = sender as Actor
    if senderActor
        int tid = OActor.GetThreadID(senderActor)
        if tid >= 0
            threadID = tid
        endif
    endif
    LogDebug("SceneStart received - Thread " + threadID + " Enabled=" + Enabled + " avail=" + _inflationAvailable)
    if !Enabled || !_inflationAvailable
        return
    endif

    Actor[] actors = OThread.GetActors(threadID)
    if !actors
        return
    endif

    int i = 0
    while i < actors.Length
        if ShouldAffect(actors[i])
            AddSceneActor(actors[i])
        endif
        i += 1
    endwhile

    StartUpdateLoop()
EndEvent

Event OnOStimSceneEnd(string eventName, string strArg, float numArg, Form sender)
    ; Resolve thread ID from sender; fall back to 0 (player thread).
    int threadID = 0
    Actor senderActor = sender as Actor
    if senderActor
        int tid = OActor.GetThreadID(senderActor)
        if tid >= 0
            threadID = tid
        endif
    endif
    LogDebug("SceneEnd received - Thread " + threadID + " Enabled=" + Enabled + " avail=" + _inflationAvailable)
    if !Enabled || !_inflationAvailable
        return
    endif

    Actor[] actors = OThread.GetActors(threadID)
    if actors && actors.Length > 0
        int i = 0
        while i < actors.Length
            int idx = FindSceneActor(actors[i])
            if idx >= 0
                MoveToDeflation(idx)
            endif
            i += 1
        endwhile
    else
        ; Thread already cleaned up — check all tracked actors
        int i = 0
        while i < _scCount
            if !OActor.IsInOStim(_scActor[i])
                MoveToDeflation(i)
            else
                i += 1
            endif
        endwhile
    endif

    if _dfCount > 0 || _scCount > 0
        StartUpdateLoop()
    endif
EndEvent

Event OnOStimOrgasm(string eventName, string strArg, float numArg, Form sender)
    ; In ostim_orgasm: numArg = orgasmer's actor position index (NOT thread ID).
    ; Get thread ID from sender (the orgasming actor) via OActor.GetThreadID.
    Actor orgasmActor = sender as Actor
    if !orgasmActor
        return
    endif
    int threadID = OActor.GetThreadID(orgasmActor)
    if threadID < 0
        threadID = 0  ; player thread fallback
    endif
    string sceneID = strArg
    LogDebug("Orgasm received - Thread " + threadID + " pos=" + (numArg as int) + " sceneID=" + sceneID + " Enabled=" + Enabled + " avail=" + _inflationAvailable)
    if !Enabled || !OrgasmInflation || !_inflationAvailable
        return
    endif

    Actor[] actors = OThread.GetActors(threadID)
    if !actors || actors.Length == 0
        LogDebug("Orgasm: GetActors returned empty for thread " + threadID)
        return
    endif

    if sceneID == ""
        LogDebug("Orgasm: sceneID empty, returning")
        return
    endif

    LogDebug("Orgasm: calling HandleOrgasmInflation actors=" + actors.Length + " scene=" + sceneID)
    HandleOrgasmInflation(sceneID, actors, orgasmActor)
EndEvent

; ========================================================================
;  ORGASM INFLATION
; ========================================================================

Function HandleOrgasmInflation(string sceneID, Actor[] actors, Actor orgasmActor)
    {Checks the current scene for vaginal, anal, and oral actions and applies belly inflation to the
    appropriate receiving actor when the qualifying penetrator/receiver orgasms.}
    ; --- Vaginal ---
    int vagIdx = OMetadata.FindAction(sceneID, "vaginalsex")
    LogDebug("HandleOrgasm: vagIdx=" + vagIdx)
    if vagIdx >= 0
        int targetPos = OMetadata.GetActionTarget(sceneID, vagIdx)
        int actorPos  = OMetadata.GetActionActor(sceneID, vagIdx)
        if targetPos >= 0 && targetPos < actors.Length
            Actor penetrator = None
            if actorPos >= 0 && actorPos < actors.Length
                penetrator = actors[actorPos]
            endif
            bool doInflate = ShouldApplyOrgasmInflation(orgasmActor, penetrator)
            LogDebug("HandleOrgasm: vag targetPos=" + targetPos + " actorPos=" + actorPos + " doInflate=" + doInflate)
            if doInflate
                ApplyOrgasmBellyInflation(actors[targetPos])
                LogDebug("Vaginal orgasm -> " + actors[targetPos].GetDisplayName())
            endif
        endif
    endif

    ; --- Anal ---
    int analIdx = OMetadata.FindAction(sceneID, "analsex")
    LogDebug("HandleOrgasm: analIdx=" + analIdx)
    if analIdx >= 0
        int targetPos = OMetadata.GetActionTarget(sceneID, analIdx)
        int actorPos  = OMetadata.GetActionActor(sceneID, analIdx)
        if targetPos >= 0 && targetPos < actors.Length
            Actor penetrator = None
            if actorPos >= 0 && actorPos < actors.Length
                penetrator = actors[actorPos]
            endif
            bool doInflate = ShouldApplyOrgasmInflation(orgasmActor, penetrator)
            LogDebug("HandleOrgasm: anal targetPos=" + targetPos + " actorPos=" + actorPos + " doInflate=" + doInflate)
            if doInflate
                ApplyOrgasmBellyInflation(actors[targetPos])
                LogDebug("Anal orgasm -> " + actors[targetPos].GetDisplayName())
            endif
        endif
    endif

    ; --- Oral (blowjob/deepthroat: performer inflates when the receiver orgasms) ---
    int oralIdx = OMetadata.FindAction(sceneID, "blowjob")
    LogDebug("HandleOrgasm: oralIdx=" + oralIdx)
    if oralIdx < 0
        oralIdx = OMetadata.FindAction(sceneID, "deepthroat")
    endif
    if oralIdx >= 0
        int performerPos = OMetadata.GetActionActor(sceneID, oralIdx)
        int receiverPos  = OMetadata.GetActionTarget(sceneID, oralIdx)
        if performerPos >= 0 && performerPos < actors.Length
            Actor receiver = None
            if receiverPos >= 0 && receiverPos < actors.Length
                receiver = actors[receiverPos]
            endif
            if ShouldApplyOrgasmInflation(orgasmActor, receiver)
                ApplyOrgasmBellyInflation(actors[performerPos])
                LogDebug("Oral orgasm -> " + actors[performerPos].GetDisplayName())
            endif
        endif
    endif
EndFunction

bool Function ShouldApplyOrgasmInflation(Actor orgasmActor, Actor expectedOrgasmActor)
    {Returns true if this orgasm qualifies for belly inflation.
    orgasmActor: the actor that orgasmed (may be None if the event did not identify one).
    expectedOrgasmActor: the actor in the penetrating role for the action being checked.
    When OrgRequireSchlong is true, the penetrating actor must have a schlong.}
    if !orgasmActor
        if OrgRequireSchlong && expectedOrgasmActor
            return OActorUtil.HasSchlong(expectedOrgasmActor)
        endif
        return true
    endif
    if expectedOrgasmActor && orgasmActor != expectedOrgasmActor
        return false
    endif
    if OrgRequireSchlong
        return OActorUtil.HasSchlong(orgasmActor)
    endif
    return true
EndFunction

Function ApplyOrgasmBellyInflation(Actor akActor)
    {Adds one orgasm's worth of belly inflation across all four morph channels for akActor.
    Logs diagnostic info comparing IFW internal state vs SKEE morph values before and after.}
    if !ShouldAffect(akActor)
        LogDebug("ApplyOrgasmBelly: ShouldAffect FALSE for " + akActor.GetDisplayName())
        return
    endif

    int idx = FindSceneActor(akActor)
    LogDebug("ApplyOrgasmBelly: actor=" + akActor.GetDisplayName() + " idx=" + idx + " belly=" + OrgBellyAmount)
    if idx < 0
        AddSceneActor(akActor)
        idx = FindSceneActor(akActor)
        if idx < 0
            return
        endif
    endif

    float ifwBeforeBelly = InflationFrameworkNative.GetInflation(akActor, kMorphBelly)
    string bellySlider = InflationFrameworkNative.GetMorphSliderName(kMorphBelly)
    float bellyMin = InflationFrameworkNative.GetMorphMinValue(kMorphBelly)
    float bellyMax = InflationFrameworkNative.GetMorphMaxValue(kMorphBelly)
    float skseBeforeBelly = 0.0
    if bellySlider != ""
        skseBeforeBelly = InflationFrameworkNative.GetMorphByName(akActor, bellySlider)
    endif

    if OrgBellyAmount > 0.0
        _scBelly[idx] = _scBelly[idx] + OrgBellyAmount
        InflationFrameworkNative.SetInflation(akActor, kMorphBelly, _scBelly[idx])
        LogDebug("ApplyOrgasmBelly: belly +" + OrgBellyAmount + " target=" + _scBelly[idx] + " range=[" + bellyMin + "," + bellyMax + "]")
    endif
    if OrgBellyMidAmount > 0.0
        _scBellyMid[idx] = _scBellyMid[idx] + OrgBellyMidAmount
        InflationFrameworkNative.SetInflation(akActor, kMorphBellyMid, _scBellyMid[idx])
    endif
    if OrgBellyUnderAmount > 0.0
        _scBellyUnder[idx] = _scBellyUnder[idx] + OrgBellyUnderAmount
        InflationFrameworkNative.SetInflation(akActor, kMorphBellyUnder, _scBellyUnder[idx])
    endif
    if OrgBellyPregnancyAmount > 0.0
        _scBellyPregnancy[idx] = _scBellyPregnancy[idx] + OrgBellyPregnancyAmount
        InflationFrameworkNative.SetInflation(akActor, kMorphBellyPregnancy, _scBellyPregnancy[idx])
    endif
    InflationFrameworkNative.ApplyMorphs(akActor)
    float ifwAfterBelly = InflationFrameworkNative.GetInflation(akActor, kMorphBelly)
    float skseAfterBelly = 0.0
    if bellySlider != ""
        skseAfterBelly = InflationFrameworkNative.GetMorphByName(akActor, bellySlider)
    endif
    LogDebug("ApplyOrgasmBelly: ApplyMorphs slider=" + bellySlider + " IFW " + ifwBeforeBelly + "->" + ifwAfterBelly + " SKEE " + skseBeforeBelly + "->" + skseAfterBelly)

    float targetBelly = _scBelly[idx]
    bool ifwMoved = (ifwAfterBelly > ifwBeforeBelly + 0.001)
    bool skseMoved = (skseAfterBelly > skseBeforeBelly + 0.001)
    bool ifwNearTarget = (ifwAfterBelly >= (targetBelly - 0.001))
    bool skseNearTarget = (skseAfterBelly >= (targetBelly - 0.001))

    if ifwNearTarget && skseNearTarget
        LogDebug("ApplyOrgasmBelly: RESULT=SUCCESS target reached by IFW+SKEE")
    elseif ifwMoved && !skseMoved
        LogDebug("ApplyOrgasmBelly: RESULT=IFW_ONLY IFW changed but slider did not. Check body/morph support for slider '" + bellySlider + "'.")
    elseif !ifwMoved && skseMoved
        LogDebug("ApplyOrgasmBelly: RESULT=SKEE_ONLY slider changed without IFW accumulation. Check IFW readback timing/state.")
    elseif !ifwMoved && !skseMoved
        LogDebug("ApplyOrgasmBelly: RESULT=NO_CHANGE neither IFW nor slider moved. Check target actor, gating, and SetInflation path.")
    else
        LogDebug("ApplyOrgasmBelly: RESULT=PARTIAL IFW nearTarget=" + ifwNearTarget + " SKEE nearTarget=" + skseNearTarget + " target=" + targetBelly)
    endif
EndFunction

; ========================================================================
;  NAMED MORPH HELPERS (nipples, labia, etc.)
; ========================================================================

float Function ApplyNamedMorphArousal(Actor akActor, string morphName, float maxVal, float currentTracked, float ratio)
    {Applies arousal-scaled delta to a named morph. Returns new tracked value.}
    if maxVal <= 0.0 || morphName == ""
        return currentTracked
    endif
    float target = ratio * maxVal
    float delta = target - currentTracked
    if delta > 0.001 || delta < -0.001
        float current = InflationFrameworkNative.GetMorphByName(akActor, morphName)
        InflationFrameworkNative.SetMorphByName(akActor, morphName, current + delta)
        InflationFrameworkNative.ApplyMorphs(akActor)
        return target
    endif
    return currentTracked
EndFunction

Function RemoveNamedMorph(Actor akActor, string morphName, float tracked)
    {Removes a named morph contribution immediately. Clamps to zero.}
    if tracked > 0.001 && morphName != ""
        float current = InflationFrameworkNative.GetMorphByName(akActor, morphName)
        float newVal = current - tracked
        if newVal < 0.0
            newVal = 0.0
        endif
        InflationFrameworkNative.SetMorphByName(akActor, morphName, newVal)
        InflationFrameworkNative.ApplyMorphs(akActor)
    endif
EndFunction

; ========================================================================
;  AROUSAL INFLATION
; ========================================================================

Function UpdateArousalInflation()
    {Per-tick update called from OnUpdate. Scales named body morphs to each scene actor's current
    excitement level and handles mid-scene rapid deflation when a penetration action stops.}
    int i = 0
    while i < _scCount
        Actor akActor = _scActor[i]
        if akActor && OActor.IsInOStim(akActor)

            ; --- Arousal-scaled morphs ---
            if ArousalInflation
                float excitement = OActor.GetExcitement(akActor)
                float ratio = excitement / 100.0

                ; --- Breasts ---
                if ArousalBreastMax > 0.0
                    float targetBreast = ratio * ArousalBreastMax
                    float delta = targetBreast - _scBreasts[i]
                    if delta > 0.001 || delta < -0.001
                        InflationFrameworkNative.ModInflation(akActor, kMorphBreasts, delta)
                        _scBreasts[i] = targetBreast
                    endif
                endif

                ; --- Nipples and Labia (named morphs) — floor at 10% of max ---
                float flooredRatio = ratio
                if flooredRatio < 0.1
                    flooredRatio = 0.1
                endif
                _scNipplePerkiness[i]  = ApplyNamedMorphArousal(akActor, NipplePerkinessName,   ArousalNipplePerkinessMax, _scNipplePerkiness[i],  flooredRatio)
                _scNippleLength[i]     = ApplyNamedMorphArousal(akActor, NippleLengthName,      ArousalNippleLengthMax,    _scNippleLength[i],     flooredRatio)
                _scNipplePuffy[i]      = ApplyNamedMorphArousal(akActor, NipplePuffyName,       ArousalNipplePuffyMax,     _scNipplePuffy[i],      flooredRatio)
                _scLabiaPuffy[i]     = ApplyNamedMorphArousal(akActor, LabiaPuffyMorphName,     ArousalLabiaPuffyMax,      _scLabiaPuffy[i],     flooredRatio)
                _scLabiaMorePuffy[i] = ApplyNamedMorphArousal(akActor, LabiaMorePuffyMorphName, ArousalLabiaMorePuffyMax,  _scLabiaMorePuffy[i], flooredRatio)
                _scLabiaProtrude[i]  = ApplyNamedMorphArousal(akActor, LabiaProtrude1MorphName, ArousalLabiaProtrude1Max,  _scLabiaProtrude[i],  flooredRatio)
                _scLabiaSpread[i]    = ApplyNamedMorphArousal(akActor, LabiaSpreadMorphName,    ArousalLabiaSpreadMax,     _scLabiaSpread[i],    flooredRatio)
                _scClit[i]           = ApplyNamedMorphArousal(akActor, ClitMorphName,           ArousalClitMax,            _scClit[i],           flooredRatio)
                _scClitSwell[i]      = ApplyNamedMorphArousal(akActor, ClitSwellMorphName,      ArousalClitSwellMax,       _scClitSwell[i],      flooredRatio)
                _scLabiaBulgogi[i]   = ApplyNamedMorphArousal(akActor, LabiaBulgogiMorphName,   ArousalLabiaBulgogiMax,    _scLabiaBulgogi[i],   flooredRatio)
                ; Inverted morphs — drop from starting value toward 0 as arousal rises
                if ArousalNipBGoneStart > 0.0
                    float nipBGoneTarget = ArousalNipBGoneStart * (1.0 - ratio)
                    float nipBGoneDelta = nipBGoneTarget - _scNipBGone[i]
                    if nipBGoneDelta > 0.001 || nipBGoneDelta < -0.001
                        float nipBGoneCurrent = InflationFrameworkNative.GetMorphByName(akActor, NipBGoneMorphName)
                        InflationFrameworkNative.SetMorphByName(akActor, NipBGoneMorphName, nipBGoneCurrent + nipBGoneDelta)
                        InflationFrameworkNative.ApplyMorphs(akActor)
                        _scNipBGone[i] = nipBGoneTarget
                    endif
                endif
                if ArousalNeatStart > 0.0
                    float neatTarget = ArousalNeatStart * (1.0 - ratio)
                    float neatDelta = neatTarget - _scNeat[i]
                    if neatDelta > 0.001 || neatDelta < -0.001
                        float neatCurrent = InflationFrameworkNative.GetMorphByName(akActor, NeatMorphName)
                        InflationFrameworkNative.SetMorphByName(akActor, NeatMorphName, neatCurrent + neatDelta)
                        InflationFrameworkNative.ApplyMorphs(akActor)
                        _scNeat[i] = neatTarget
                    endif
                endif
            endif

            ; --- Rapid mid-scene deflation when penetration action stops ---
            if _scBelly[i] > 0.001 || _scBellyMid[i] > 0.001 || _scBellyUnder[i] > 0.001 || _scBellyPregnancy[i] > 0.001
                int threadID = OActor.GetThreadID(akActor)
                string currentScene = OThread.GetScene(threadID)
                bool stillPenetrating = false
                if currentScene != ""
                    if OMetadata.FindAction(currentScene, "vaginalsex") >= 0 || OMetadata.FindAction(currentScene, "analsex") >= 0
                        stillPenetrating = true
                    endif
                endif
                if !stillPenetrating
                    float ticksIn10s = RapidDeflationTime / SceneUpdateInterval
                    if ticksIn10s < 1.0
                        ticksIn10s = 1.0
                    endif
                    float removeRatio = 1.0 / ticksIn10s
                    _scBelly[i]          = _scBelly[i] - (_scBelly[i] * removeRatio)
                    _scBellyMid[i]       = _scBellyMid[i] - (_scBellyMid[i] * removeRatio)
                    _scBellyUnder[i]     = _scBellyUnder[i] - (_scBellyUnder[i] * removeRatio)
                    _scBellyPregnancy[i] = _scBellyPregnancy[i] - (_scBellyPregnancy[i] * removeRatio)
                    if _scBelly[i] < 0.001
                        _scBelly[i] = 0.0
                    endif
                    if _scBellyMid[i] < 0.001
                        _scBellyMid[i] = 0.0
                    endif
                    if _scBellyUnder[i] < 0.001
                        _scBellyUnder[i] = 0.0
                    endif
                    if _scBellyPregnancy[i] < 0.001
                        _scBellyPregnancy[i] = 0.0
                    endif
                    InflationFrameworkNative.SetInflation(akActor, kMorphBelly,          _scBelly[i])
                    InflationFrameworkNative.SetInflation(akActor, kMorphBellyMid,       _scBellyMid[i])
                    InflationFrameworkNative.SetInflation(akActor, kMorphBellyUnder,     _scBellyUnder[i])
                    InflationFrameworkNative.SetInflation(akActor, kMorphBellyPregnancy, _scBellyPregnancy[i])
                    InflationFrameworkNative.ApplyMorphs(akActor)
                endif
            endif

            i += 1
        else
            ; Actor left scene without us catching the end event
            MoveToDeflation(i)
        endif
    endwhile
EndFunction

; ========================================================================
;  UPDATE LOOP
; ========================================================================

Function StartUpdateLoop()
    {Starts a RegisterForSingleUpdate timer if one is not already pending. Uses SceneUpdateInterval
    while actors are in scenes; switches to the slower DeflationInterval when only deflation remains.}
    if _updating
        return
    endif
    _updating = true
    float interval = SceneUpdateInterval
    if _scCount == 0 && _dfCount > 0
        interval = DeflationInterval
    endif
    RegisterForSingleUpdate(interval)
EndFunction

Event OnUpdate()
    _updating = false

    if !Enabled || !_inflationAvailable
        return
    endif

    if _scCount > 0
        UpdateArousalInflation()
    endif

    if _dfCount > 0 && DeflationEnabled
        UpdateDeflation()
    endif

    if _scCount > 0 || _dfCount > 0
        float interval = SceneUpdateInterval
        if _scCount == 0
            interval = DeflationInterval
        endif
        _updating = true
        RegisterForSingleUpdate(interval)
    endif
EndEvent

; ========================================================================
;  DEFLATION
; ========================================================================

Function MoveToDeflation(int scIdx)
    {Removes an actor from scene tracking, immediately undoes all arousal-only morphs, then queues
    any accumulated belly inflation for gradual post-scene deflation (if DeflationEnabled is true).}
    if scIdx < 0 || scIdx >= _scCount
        return
    endif

    Actor akActor             = _scActor[scIdx]
    float totalBreasts        = _scBreasts[scIdx]
    float totalNipplePerkiness   = _scNipplePerkiness[scIdx]
    float totalNippleLength      = _scNippleLength[scIdx]
    float totalNipplePuffy       = _scNipplePuffy[scIdx]
    float totalLabiaPuffy        = _scLabiaPuffy[scIdx]
    float totalLabiaMorePuffy = _scLabiaMorePuffy[scIdx]
    float totalLabiaProtrude  = _scLabiaProtrude[scIdx]
    float totalLabiaSpread    = _scLabiaSpread[scIdx]
    float totalClit           = _scClit[scIdx]
    float totalClitSwell      = _scClitSwell[scIdx]
    float totalLabiaBulgogi   = _scLabiaBulgogi[scIdx]
    float totalNipBGone       = _scNipBGone[scIdx]
    float totalNeat           = _scNeat[scIdx]
    float totalBelly          = _scBelly[scIdx]
    float totalMid            = _scBellyMid[scIdx]
    float totalUnder          = _scBellyUnder[scIdx]
    float totalPregnancy      = _scBellyPregnancy[scIdx]

    ; Arousal morphs are temporary — remove immediately
    if totalBreasts > 0.001
        InflationFrameworkNative.ModInflation(akActor, kMorphBreasts, -totalBreasts)
    endif
    RemoveNamedMorph(akActor, NipplePerkinessName,     totalNipplePerkiness)
    RemoveNamedMorph(akActor, NippleLengthName,        totalNippleLength)
    RemoveNamedMorph(akActor, NipplePuffyName,         totalNipplePuffy)
    RemoveNamedMorph(akActor, LabiaPuffyMorphName,     totalLabiaPuffy)
    RemoveNamedMorph(akActor, LabiaMorePuffyMorphName, totalLabiaMorePuffy)
    RemoveNamedMorph(akActor, LabiaProtrude1MorphName, totalLabiaProtrude)
    RemoveNamedMorph(akActor, LabiaSpreadMorphName,    totalLabiaSpread)
    RemoveNamedMorph(akActor, ClitMorphName,           totalClit)
    RemoveNamedMorph(akActor, ClitSwellMorphName,      totalClitSwell)
    RemoveNamedMorph(akActor, LabiaBulgogiMorphName,   totalLabiaBulgogi)
    RemoveNamedMorph(akActor, NipBGoneMorphName,       totalNipBGone)
    RemoveNamedMorph(akActor, NeatMorphName,           totalNeat)

    RemoveSceneActor(scIdx)

    ; Orgasm belly inflation deflates gradually
    bool hasInflation = (totalBelly > 0.001) || (totalMid > 0.001) || \
                        (totalUnder > 0.001) || (totalPregnancy > 0.001)
    if hasInflation && DeflationEnabled
        AddDeflationActor(akActor, totalBelly, totalMid, totalUnder, totalPregnancy)
        LogDebug("Queued deflation for " + akActor.GetDisplayName())
    endif
EndFunction

Function UpdateDeflation()
    {Per-tick update for post-scene deflation. After DeflationDelay has elapsed, removes DeflationRate
    per tick from each belly morph channel. Cleans up fully-deflated actors from the tracking array.}
    float now = Utility.GetCurrentRealTime()
    int i = 0
    while i < _dfCount
        if (now - _dfTime[i]) >= DeflationDelay
            Actor akActor = _dfActor[i]
            bool allDone = true

            if _dfBelly[i] > 0.001
                float amt = DeflationRate
                if amt > _dfBelly[i]
                    amt = _dfBelly[i]
                endif
                InflationFrameworkNative.ModInflation(akActor, kMorphBelly, -amt)
                _dfBelly[i] = _dfBelly[i] - amt
                allDone = false
            endif

            if _dfBellyMid[i] > 0.001
                float amt = DeflationRate
                if amt > _dfBellyMid[i]
                    amt = _dfBellyMid[i]
                endif
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyMid, -amt)
                _dfBellyMid[i] = _dfBellyMid[i] - amt
                allDone = false
            endif

            if _dfBellyUnder[i] > 0.001
                float amt = DeflationRate
                if amt > _dfBellyUnder[i]
                    amt = _dfBellyUnder[i]
                endif
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyUnder, -amt)
                _dfBellyUnder[i] = _dfBellyUnder[i] - amt
                allDone = false
            endif

            if _dfBellyPregnancy[i] > 0.001
                float amt = DeflationRate
                if amt > _dfBellyPregnancy[i]
                    amt = _dfBellyPregnancy[i]
                endif
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyPregnancy, -amt)
                _dfBellyPregnancy[i] = _dfBellyPregnancy[i] - amt
                allDone = false
            endif

            if allDone
                LogDebug("Deflation complete for " + akActor.GetDisplayName())
                RemoveDeflationActor(i)
            else
                i += 1
            endif
        else
            i += 1
        endif
    endwhile
EndFunction

; ========================================================================
;  SCENE ACTOR ARRAY MANAGEMENT
; ========================================================================

int Function FindSceneActor(Actor akActor)
    {Returns the index of akActor in the scene-tracking array, or -1 if not found.}
    int i = 0
    while i < _scCount
        if _scActor[i] == akActor
            return i
        endif
        i += 1
    endwhile
    return -1
EndFunction

Function AddSceneActor(Actor akActor)
    {Adds akActor to scene tracking. If the actor is currently in the deflation queue (e.g. entering
    a new scene while still deflating from a previous one), carries their belly inflation forward.
    Applies a 10% morph floor to all arousal morphs immediately on scene entry.}
    if _scCount >= 20 || FindSceneActor(akActor) >= 0
        return
    endif

    ; Carry over any in-progress belly deflation (orgasm amounts)
    float cBelly = 0.0
    float cMid   = 0.0
    float cUnder = 0.0
    float cPreg  = 0.0
    int dfIdx = FindDeflationActor(akActor)
    if dfIdx >= 0
        cBelly = _dfBelly[dfIdx]
        cMid   = _dfBellyMid[dfIdx]
        cUnder = _dfBellyUnder[dfIdx]
        cPreg  = _dfBellyPregnancy[dfIdx]
        RemoveDeflationActor(dfIdx)
    endif

    _scActor[_scCount]            = akActor
    _scBreasts[_scCount]          = 0.0
    _scNipplePerkiness[_scCount]  = 0.0
    _scNippleLength[_scCount]     = 0.0
    _scNipplePuffy[_scCount]      = 0.0
    _scLabiaPuffy[_scCount]       = 0.0
    _scLabiaMorePuffy[_scCount]   = 0.0
    _scLabiaProtrude[_scCount]    = 0.0
    _scLabiaSpread[_scCount]      = 0.0
    _scClit[_scCount]             = 0.0
    _scClitSwell[_scCount]        = 0.0
    _scLabiaBulgogi[_scCount]     = 0.0
    _scNipBGone[_scCount]         = 0.0
    _scNeat[_scCount]             = 0.0
    _scBelly[_scCount]            = cBelly
    _scBellyMid[_scCount]         = cMid
    _scBellyUnder[_scCount]       = cUnder
    _scBellyPregnancy[_scCount]   = cPreg

    ; Apply 10% floor immediately on scene entry (excludes breasts)
    if ArousalInflation
        float floor = 0.1
        _scNipplePerkiness[_scCount]  = ApplyNamedMorphArousal(akActor, NipplePerkinessName,     ArousalNipplePerkinessMax, 0.0, floor)
        _scNippleLength[_scCount]     = ApplyNamedMorphArousal(akActor, NippleLengthName,        ArousalNippleLengthMax,    0.0, floor)
        _scNipplePuffy[_scCount]      = ApplyNamedMorphArousal(akActor, NipplePuffyName,         ArousalNipplePuffyMax,     0.0, floor)
        _scLabiaPuffy[_scCount]       = ApplyNamedMorphArousal(akActor, LabiaPuffyMorphName,     ArousalLabiaPuffyMax,      0.0, floor)
        _scLabiaMorePuffy[_scCount]   = ApplyNamedMorphArousal(akActor, LabiaMorePuffyMorphName, ArousalLabiaMorePuffyMax,  0.0, floor)
        _scLabiaProtrude[_scCount]    = ApplyNamedMorphArousal(akActor, LabiaProtrude1MorphName, ArousalLabiaProtrude1Max,  0.0, floor)
        _scLabiaSpread[_scCount]      = ApplyNamedMorphArousal(akActor, LabiaSpreadMorphName,    ArousalLabiaSpreadMax,     0.0, floor)
        _scClit[_scCount]             = ApplyNamedMorphArousal(akActor, ClitMorphName,           ArousalClitMax,            0.0, floor)
        _scClitSwell[_scCount]        = ApplyNamedMorphArousal(akActor, ClitSwellMorphName,      ArousalClitSwellMax,       0.0, floor)
        _scLabiaBulgogi[_scCount]     = ApplyNamedMorphArousal(akActor, LabiaBulgogiMorphName,   ArousalLabiaBulgogiMax,    0.0, floor)
        ; Inverted morphs — apply starting value immediately (drops toward 0 as arousal rises)
        if ArousalNipBGoneStart > 0.0
            float nipBGoneCurrent = InflationFrameworkNative.GetMorphByName(akActor, NipBGoneMorphName)
            InflationFrameworkNative.SetMorphByName(akActor, NipBGoneMorphName, nipBGoneCurrent + ArousalNipBGoneStart)
            InflationFrameworkNative.ApplyMorphs(akActor)
            _scNipBGone[_scCount] = ArousalNipBGoneStart
        endif
        if ArousalNeatStart > 0.0
            float neatCurrent = InflationFrameworkNative.GetMorphByName(akActor, NeatMorphName)
            InflationFrameworkNative.SetMorphByName(akActor, NeatMorphName, neatCurrent + ArousalNeatStart)
            InflationFrameworkNative.ApplyMorphs(akActor)
            _scNeat[_scCount] = ArousalNeatStart
        endif
    endif

    _scCount += 1
EndFunction

Function RemoveSceneActor(int index)
    {Removes the entry at the given index from the scene-tracking array using swap-with-last (O(1)).}
    if index < 0 || index >= _scCount
        return
    endif
    _scCount -= 1
    if index < _scCount
        _scActor[index]            = _scActor[_scCount]
        _scBreasts[index]          = _scBreasts[_scCount]
        _scNipplePerkiness[index]  = _scNipplePerkiness[_scCount]
        _scNippleLength[index]     = _scNippleLength[_scCount]
        _scNipplePuffy[index]      = _scNipplePuffy[_scCount]
        _scLabiaPuffy[index]       = _scLabiaPuffy[_scCount]
        _scLabiaMorePuffy[index]   = _scLabiaMorePuffy[_scCount]
        _scLabiaProtrude[index]    = _scLabiaProtrude[_scCount]
        _scLabiaSpread[index]      = _scLabiaSpread[_scCount]
        _scClit[index]             = _scClit[_scCount]
        _scClitSwell[index]        = _scClitSwell[_scCount]
        _scLabiaBulgogi[index]     = _scLabiaBulgogi[_scCount]
        _scNipBGone[index]         = _scNipBGone[_scCount]
        _scNeat[index]             = _scNeat[_scCount]
        _scBelly[index]            = _scBelly[_scCount]
        _scBellyMid[index]         = _scBellyMid[_scCount]
        _scBellyUnder[index]       = _scBellyUnder[_scCount]
        _scBellyPregnancy[index]   = _scBellyPregnancy[_scCount]
    endif
    _scActor[_scCount] = None
EndFunction

; ========================================================================
;  DEFLATION ACTOR ARRAY MANAGEMENT
; ========================================================================

int Function FindDeflationActor(Actor akActor)
    {Returns the index of akActor in the deflation-tracking array, or -1 if not found.}
    int i = 0
    while i < _dfCount
        if _dfActor[i] == akActor
            return i
        endif
        i += 1
    endwhile
    return -1
EndFunction

Function AddDeflationActor(Actor akActor, float belly, float bellyMid, float bellyUnder, float bellyPreg)
    {Adds akActor to post-scene deflation tracking with the given inflation amounts. If the actor is
    already tracked, the new amounts are accumulated onto the existing entry and its timer is reset.}
    if _dfCount >= 20
        return
    endif
    int existing = FindDeflationActor(akActor)
    if existing >= 0
        _dfBelly[existing]          = _dfBelly[existing] + belly
        _dfBellyMid[existing]       = _dfBellyMid[existing] + bellyMid
        _dfBellyUnder[existing]     = _dfBellyUnder[existing] + bellyUnder
        _dfBellyPregnancy[existing] = _dfBellyPregnancy[existing] + bellyPreg
        _dfTime[existing]           = Utility.GetCurrentRealTime()
        return
    endif
    _dfActor[_dfCount]          = akActor
    _dfBelly[_dfCount]          = belly
    _dfBellyMid[_dfCount]       = bellyMid
    _dfBellyUnder[_dfCount]     = bellyUnder
    _dfBellyPregnancy[_dfCount] = bellyPreg
    _dfTime[_dfCount]           = Utility.GetCurrentRealTime()
    _dfCount += 1
EndFunction

Function RemoveDeflationActor(int index)
    {Removes the entry at the given index from the deflation-tracking array using swap-with-last (O(1)).}
    if index < 0 || index >= _dfCount
        return
    endif
    _dfCount -= 1
    if index < _dfCount
        _dfActor[index]          = _dfActor[_dfCount]
        _dfBelly[index]          = _dfBelly[_dfCount]
        _dfBellyMid[index]       = _dfBellyMid[_dfCount]
        _dfBellyUnder[index]     = _dfBellyUnder[_dfCount]
        _dfBellyPregnancy[index] = _dfBellyPregnancy[_dfCount]
        _dfTime[index]           = _dfTime[_dfCount]
    endif
    _dfActor[_dfCount] = None
EndFunction

; ========================================================================
;  UTILITY
; ========================================================================

bool Function ShouldAffect(Actor akActor)
    {Returns true if akActor should receive morph effects, based on the AffectPlayer / AffectNPC settings.}
    if !akActor
        return false
    endif
    if akActor == Game.GetPlayer()
        return AffectPlayer
    endif
    return AffectNPC
EndFunction

Function ResetAllInflation()
    {Emergency reset. Call via console: OStimInflationFWQuest.ResetAllInflation()}
    int i = 0
    while i < _scCount
        Actor akActor = _scActor[i]
        if akActor
            if _scBreasts[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBreasts, -_scBreasts[i])
            endif
            RemoveNamedMorph(akActor, NipplePerkinessName,     _scNipplePerkiness[i])
            RemoveNamedMorph(akActor, NippleLengthName,        _scNippleLength[i])
            RemoveNamedMorph(akActor, NipplePuffyName,         _scNipplePuffy[i])
            RemoveNamedMorph(akActor, NipBGoneMorphName,       _scNipBGone[i])
            RemoveNamedMorph(akActor, LabiaPuffyMorphName,     _scLabiaPuffy[i])
            RemoveNamedMorph(akActor, LabiaMorePuffyMorphName, _scLabiaMorePuffy[i])
            RemoveNamedMorph(akActor, LabiaProtrude1MorphName, _scLabiaProtrude[i])
            RemoveNamedMorph(akActor, LabiaSpreadMorphName,    _scLabiaSpread[i])
            RemoveNamedMorph(akActor, ClitMorphName,           _scClit[i])
            RemoveNamedMorph(akActor, ClitSwellMorphName,      _scClitSwell[i])
            RemoveNamedMorph(akActor, LabiaBulgogiMorphName,   _scLabiaBulgogi[i])
            RemoveNamedMorph(akActor, NeatMorphName,           _scNeat[i])
            if _scBelly[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBelly, -_scBelly[i])
            endif
            if _scBellyMid[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyMid, -_scBellyMid[i])
            endif
            if _scBellyUnder[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyUnder, -_scBellyUnder[i])
            endif
            if _scBellyPregnancy[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyPregnancy, -_scBellyPregnancy[i])
            endif
        endif
        i += 1
    endwhile

    i = 0
    while i < _dfCount
        Actor akActor = _dfActor[i]
        if akActor
            if _dfBelly[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBelly, -_dfBelly[i])
            endif
            if _dfBellyMid[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyMid, -_dfBellyMid[i])
            endif
            if _dfBellyUnder[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyUnder, -_dfBellyUnder[i])
            endif
            if _dfBellyPregnancy[i] > 0.001
                InflationFrameworkNative.ModInflation(akActor, kMorphBellyPregnancy, -_dfBellyPregnancy[i])
            endif
        endif
        i += 1
    endwhile

    InitArrays()
    Debug.Notification("OStim Inflation FW: Reset complete")
    Log("Full reset performed")
EndFunction

Function Log(string msg)
    {Writes msg to the Papyrus log with the [OStimInflationFW] prefix. Always active.}
    Debug.Trace("[OStimInflationFW] " + msg)
EndFunction

Function LogDebug(string msg)
    {Writes msg to the Papyrus log only when DebugMode is true.}
    if DebugMode
        Debug.Trace("[OStimInflationFW] " + msg)
    endif
EndFunction
