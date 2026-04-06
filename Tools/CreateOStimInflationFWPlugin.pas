unit CreateOStimInflationFWPlugin;
{
  SSEEdit Pascal Script
  =====================
  Creates OStimInflationFW.esp — the plugin file for the
  OStim x Inflation Framework NG integration mod.

  HOW TO RUN:
    1. Copy this file to:  <SSEEdit folder>\Edit Scripts\
    2. Open SSEEdit. Load at minimum: Skyrim.esm
    3. Tools → Apply Script → CreateOStimInflationFWPlugin
    4. Check the Messages tab for status output
    5. Close SSEEdit — save when prompted

  WHAT IT CREATES:
    • Quest "OStimInflationFWQuest" (Start Game Enabled, Priority 50)
    • Script OStimInflationFW attached with all default property values
    • Player reference alias "PlayerRef" (Forced Reference → Player)
    • Script OStimInflationFWAlias on the alias (if the high-level
      alias API is available), otherwise a manual step is printed.

  AFTER RUNNING:
    • Note the Quest FormID printed in the Messages tab.
    • Open Data\MCM\Config\OStimInflationFW\config.json and replace
      every "0x800" with the local FormID shown (usually still 0x800
      if the quest is the only new record in the plugin).
}

// =============================================================================
//  HELPER: Add a Bool-type Papyrus script property
// =============================================================================
procedure AddBoolProp(aProps: IInterface; const aName: string; aValue: Boolean);
var
  prop: IInterface;
begin
  prop := ElementAssign(aProps, HighInteger, nil, False);
  SetEditValue(ElementByPath(prop, 'propertyName'), aName);
  SetEditValue(ElementByPath(prop, 'Type'),  '5');  // 5 = Bool
  SetEditValue(ElementByPath(prop, 'Flags'), '1');  // 1 = Edited
  if aValue then
    SetEditValue(ElementByPath(prop, 'Value\Bool'), '1')
  else
    SetEditValue(ElementByPath(prop, 'Value\Bool'), '0');
end;

// =============================================================================
//  HELPER: Add a Float-type Papyrus script property
// =============================================================================
procedure AddFloatProp(aProps: IInterface; const aName: string; const aValue: string);
var
  prop: IInterface;
begin
  prop := ElementAssign(aProps, HighInteger, nil, False);
  SetEditValue(ElementByPath(prop, 'propertyName'), aName);
  SetEditValue(ElementByPath(prop, 'Type'),  '4');  // 4 = Float
  SetEditValue(ElementByPath(prop, 'Flags'), '1');  // 1 = Edited
  SetEditValue(ElementByPath(prop, 'Value\Float'), aValue);
end;

// =============================================================================
//  HELPER: Add a String-type Papyrus script property
// =============================================================================
procedure AddStringProp(aProps: IInterface; const aName: string; const aValue: string);
var
  prop: IInterface;
begin
  prop := ElementAssign(aProps, HighInteger, nil, False);
  SetEditValue(ElementByPath(prop, 'propertyName'), aName);
  SetEditValue(ElementByPath(prop, 'Type'),  '2');  // 2 = String
  SetEditValue(ElementByPath(prop, 'Flags'), '1');
  SetEditValue(ElementByPath(prop, 'Value\String'), aValue);
end;

// =============================================================================
//  HELPER: Add an Object-type Papyrus script property
// =============================================================================
procedure AddObjectProp(aProps: IInterface; const aName: string; aFormIDHex: string);
var
  prop: IInterface;
  formHex: string;
begin
  prop := ElementAssign(aProps, HighInteger, nil, False);
  SetEditValue(ElementByPath(prop, 'propertyName'), aName);
  SetEditValue(ElementByPath(prop, 'Type'),  '1');  // 1 = Object
  SetEditValue(ElementByPath(prop, 'Flags'), '1');

  formHex := aFormIDHex;
  if (Length(formHex) >= 2) and (Copy(LowerCase(formHex), 1, 2) = '0x') then
    formHex := Copy(formHex, 3, Length(formHex) - 2);
  if (Length(formHex) >= 1) and (Copy(formHex, 1, 1) = '$') then
    formHex := Copy(formHex, 2, Length(formHex) - 1);
  while Length(formHex) < 8 do
    formHex := '0' + formHex;
  if Length(formHex) > 8 then
    formHex := Copy(formHex, Length(formHex) - 7, 8);

  // Object v2 format: FormID + Alias (-1 = no alias)
  SetEditValue(ElementByPath(prop, 'Value\Object Union\Object v2\FormID'), formHex);
  SetEditValue(ElementByPath(prop, 'Value\Object Union\Object v2\Alias'), '-1');
end;

// =============================================================================
//  MAIN
// =============================================================================
function Initialize: integer;
var
  plugin, questGroup, qust: IInterface;
  vmad, scripts, script, props: IInterface;
  aliases, alias, aliasVmad, aliasScripts, aliasScript, aliasProps: IInterface;
  ostimFile, ifwFile: IInterface;
  ifwMasterName: string;
  localFormID: Cardinal;
  localFormIDHex: string;
  aliasScriptOK, hasIFWMaster: Boolean;
begin
  Result := 0;
  AddMessage('');
  AddMessage('================================================');
  AddMessage(' OStim Inflation FW — ESP Setup Script');
  AddMessage('================================================');

  // ---------------------------------------------------------------------------
  // 1.  Create the plugin file
  // ---------------------------------------------------------------------------
  plugin := AddNewFileName('OStimInflationFW.esp');
  if not Assigned(plugin) then begin
    AddMessage('ERROR: AddNewFileName failed. Aborting.');
    Result := 1;
    Exit;
  end;

  // Required base game master (needed for the Player reference).
  AddMasterIfMissing(plugin, 'Skyrim.esm');

  // Hard dependency #1: OStimNG plugin.
  ostimFile := FileByName('OStim.esp');
  if not Assigned(ostimFile) then begin
    AddMessage('ERROR: OStim.esp is not loaded.');
    AddMessage('Load OStim.esp in xEdit, then run this script again.');
    Result := 1;
    Exit;
  end;
  AddMasterIfMissing(plugin, 'OStim.esp');

  // Hard dependency #2: Inflation Framework NG.
  // Some IFW builds are SKSE-only (no plugin), so add a plugin master only if one is present.
  hasIFWMaster := False;
  if Assigned(FileByName('Morph Inflation Framework NG.esp')) then begin
    ifwMasterName := 'Morph Inflation Framework NG.esp';
    hasIFWMaster := True;
  end else if Assigned(FileByName('InflationFrameworkNG.esp')) then begin
    ifwMasterName := 'InflationFrameworkNG.esp';
    hasIFWMaster := True;
  end else if Assigned(FileByName('InflationFramework.esp')) then begin
    ifwMasterName := 'InflationFramework.esp';
    hasIFWMaster := True;
  end else if Assigned(FileByName('MorphInflationFrameworkNG.esp')) then begin
    ifwMasterName := 'MorphInflationFrameworkNG.esp';
    hasIFWMaster := True;
  end;

  if hasIFWMaster then begin
    ifwFile := FileByName(ifwMasterName);
    if Assigned(ifwFile) then
      AddMasterIfMissing(plugin, ifwMasterName);
    AddMessage('Dependency master added: ' + ifwMasterName);
  end else begin
    AddMessage('NOTICE: No IFW plugin master detected among loaded files.');
    AddMessage('This is expected for SKSE-only IFW installs (DLL + scripts, no .esp).');
    AddMessage('Runtime dependency is still enforced by script API checks.');
  end;

  AddMessage('[1/4] Plugin file created: OStimInflationFW.esp');

  // ---------------------------------------------------------------------------
  // 2.  Create the Quest record
  // ---------------------------------------------------------------------------
  questGroup := Add(plugin, 'QUST', True);
  qust       := Add(questGroup, 'QUST', True);

  if not Assigned(qust) then begin
    AddMessage('ERROR: Could not create QUST record. Aborting.');
    Result := 1;
    Exit;
  end;

  // Editor ID and display name
  SetEditValue(ElementBySignature(qust, 'EDID'), 'OStimInflationFWQuest');

  Add(qust, 'FULL', True);
  SetEditValue(ElementBySignature(qust, 'FULL'), 'OStim Inflation FW');

  // DNAM: quest flags + priority
  Add(qust, 'DNAM', True);
  SetEditValue(ElementByPath(qust, 'DNAM\Flags\Start Game Enabled'), '1');
  SetEditValue(ElementByPath(qust, 'DNAM\Priority'), '50');

  // Store the local FormID for use in the alias script property and MCM note
  localFormID    := FormID(qust) and $00FFFFFF;
  localFormIDHex := '0x' + IntToHex(localFormID, 3);

  AddMessage('[2/4] Quest created:  OStimInflationFWQuest  (local FormID ' + localFormIDHex + ')');

  // ---------------------------------------------------------------------------
  // 3.  Attach OStimInflationFW script via VMAD
  // ---------------------------------------------------------------------------
  Add(qust, 'VMAD', True);
  vmad := ElementBySignature(qust, 'VMAD');
  SetEditValue(ElementByPath(vmad, 'Version'),       '5');
  SetEditValue(ElementByPath(vmad, 'Object Format'), '2');

  scripts := ElementByPath(vmad, 'Scripts');
  script  := ElementAssign(scripts, HighInteger, nil, False);
  SetEditValue(ElementByPath(script, 'scriptName'), 'OStimInflationFW');
  SetEditValue(ElementByPath(script, 'Flags'),      '0');

  props := ElementByPath(script, 'Properties');

  // ── Bool properties ───────────────────────────────────────────────────────
  AddBoolProp(props, 'Enabled',           True);
  AddBoolProp(props, 'AffectPlayer',      True);
  AddBoolProp(props, 'AffectNPC',         True);
  AddBoolProp(props, 'DebugMode',         False);
  AddBoolProp(props, 'OrgasmInflation',   True);
  AddBoolProp(props, 'OrgRequireSchlong', True);
  AddBoolProp(props, 'ArousalInflation',  True);
  AddBoolProp(props, 'DeflationEnabled',  True);

  // ── Float properties ──────────────────────────────────────────────────────
  AddFloatProp(props, 'OrgBellyAmount',          '0.12');
  AddFloatProp(props, 'OrgBellyMidAmount',       '0.08');
  AddFloatProp(props, 'OrgBellyUnderAmount',     '0.04');
  AddFloatProp(props, 'OrgBellyPregnancyAmount', '0.04');
  AddFloatProp(props, 'ArousalBreastMax',        '0.05');
  AddFloatProp(props, 'SceneUpdateInterval',     '5.0');
  AddFloatProp(props, 'DeflationRate',           '0.01');
  AddFloatProp(props, 'DeflationInterval',       '30.0');
  AddFloatProp(props, 'DeflationDelay',          '60.0');
  AddFloatProp(props, 'RapidDeflationTime',      '10.0');

  // ── Extra nipple morph properties (GT Softbody) ───────────────────────────
  AddFloatProp(props,  'ArousalNipplePerkinessMax', '0.50');
  AddStringProp(props, 'NipplePerkinessName',       'NipplePerkiness');
  AddFloatProp(props,  'ArousalNippleLengthMax',    '0.30');
  AddStringProp(props, 'NippleLengthName',          'NippleLength');
  AddFloatProp(props,  'ArousalNipplePuffyMax',     '0.30');
  AddStringProp(props, 'NipplePuffyName',           'NipplePuffy_v2');

  // ── Labia morph properties (GT Softbody) ──────────────────────────────────
  AddFloatProp(props,  'ArousalLabiaPuffyMax',     '0.50');
  AddStringProp(props, 'LabiaPuffyMorphName',      'Labiapuffyness');
  AddFloatProp(props,  'ArousalLabiaMorePuffyMax', '0.30');
  AddStringProp(props, 'LabiaMorePuffyMorphName',  'LabiaMorePuffyness_v2');
  AddFloatProp(props,  'ArousalLabiaProtrude1Max', '0.30');
  AddStringProp(props, 'LabiaProtrude1MorphName',  'Labiaprotrude');
  AddFloatProp(props,  'ArousalLabiaSpreadMax',    '0.30');
  AddStringProp(props, 'LabiaSpreadMorphName',     'Labiaspread');
  AddFloatProp(props,  'ArousalClitMax',           '0.30');
  AddStringProp(props, 'ClitMorphName',            'Clit');
  AddFloatProp(props,  'ArousalClitSwellMax',      '0.30');
  AddStringProp(props, 'ClitSwellMorphName',       'ClitSwell_v2');
  AddFloatProp(props,  'ArousalLabiaBulgogiMax',   '0.50');
  AddStringProp(props, 'LabiaBulgogiMorphName',    'LabiaBulgogi_v2');
  AddFloatProp(props,  'ArousalNipBGoneStart',     '0.50');
  AddStringProp(props, 'NipBGoneMorphName',        'NipBGone');
  AddFloatProp(props,  'ArousalNeatStart',         '0.90');
  AddStringProp(props, 'NeatMorphName',            'LabiaNeat_v2');

  AddMessage('[3/4] Script attached: OStimInflationFW  (' +
             IntToStr(ElementCount(props)) + ' properties)');

  // Attach MCM bridge script so MCM Helper can register this config.
  script := ElementAssign(scripts, HighInteger, nil, False);
  SetEditValue(ElementByPath(script, 'scriptName'), 'OStimInflationFW_MCM');
  SetEditValue(ElementByPath(script, 'Flags'),      '0');
  props := ElementByPath(script, 'Properties');
  AddObjectProp(props, 'Main', IntToHex(localFormID, 8));
  AddMessage('      Script attached: OStimInflationFW_MCM');

  // ---------------------------------------------------------------------------
  // 4.  Add Player Reference Alias
  //
  //  A quest alias is stored as a sequential block of subrecords:
  //    ALST (alias ID) … ALID (name) … FNAM (flags) … ALFR (forced ref) …
  //    [VMAD with alias script] … ALED (end marker)
  //
  //  We first write the raw subrecords, then attempt to attach the alias
  //  script through SSEEdit's high-level Aliases path.  If that path isn't
  //  available in the version you're running, the script prints manual steps.
  // ---------------------------------------------------------------------------

  // Alias ID counter — 0 for the first (and only) alias
  Add(qust, 'ALST', True);
  SetEditValue(ElementBySignature(qust, 'ALST'), '0');

  // Placeholder subrecords — values set below via the high-level Aliases path
  Add(qust, 'ALID', True);
  Add(qust, 'ALFR', True);

  // ── Alias script via high-level Aliases path ──────────────────────────────
  // This path also gives us proper element access for ALID and ALFR.
  aliasScriptOK := False;

  aliases := ElementByPath(qust, 'Aliases');
  if Assigned(aliases) and (ElementCount(aliases) > 0) then begin
    alias := ElementByIndex(aliases, 0);

    if Assigned(alias) then begin
      // Set alias name and forced reference via ElementByPath
      SetEditValue(ElementByPath(alias, 'ALID'), 'PlayerRef');
      SetEditValue(ElementByPath(alias, 'ALFR'), '00000014');

      // Try 'Script' path first (SSEEdit 4.x naming), then 'VMAD'
      Add(alias, 'Script', True);
      aliasVmad := ElementByPath(alias, 'Script');
      if not Assigned(aliasVmad) then begin
        Add(alias, 'VMAD', True);
        aliasVmad := ElementByPath(alias, 'VMAD');
      end;

      if Assigned(aliasVmad) then begin
        SetEditValue(ElementByPath(aliasVmad, 'Version'),       '5');
        SetEditValue(ElementByPath(aliasVmad, 'Object Format'), '2');

        aliasScripts := ElementByPath(aliasVmad, 'Scripts');
        aliasScript  := ElementAssign(aliasScripts, HighInteger, nil, False);
        SetEditValue(ElementByPath(aliasScript, 'scriptName'), 'OStimInflationFWAlias');
        SetEditValue(ElementByPath(aliasScript, 'Flags'),      '0');

        aliasProps := ElementByPath(aliasScript, 'Properties');

        // 'Main' property: Object pointing back to the quest
        AddObjectProp(aliasProps, 'Main',
          IntToHex(localFormID, 8));   // local FormID (high byte 00 = self-reference)

        aliasScriptOK := True;
        AddMessage('      Alias script attached: OStimInflationFWAlias  (Main → quest)');
      end;
    end;
  end;

  // End-of-alias marker (required)
  Add(qust, 'ALED', True);

  AddMessage('[4/4] Player alias created: PlayerRef  →  Player (00000014)');

  // ---------------------------------------------------------------------------
  // 5.  Summary and manual-step instructions
  // ---------------------------------------------------------------------------
  AddMessage('');
  AddMessage('================================================');
  AddMessage(' Setup Complete');
  AddMessage('================================================');
  AddMessage('Quest FormID (local):  ' + localFormIDHex);
  AddMessage('');

  if not aliasScriptOK then begin
    AddMessage('ACTION REQUIRED — Alias script was not auto-attached.');
    AddMessage('If "PlayerRef" is not visible under Aliases in your xEdit build, run:');
    AddMessage('  Tools → Apply Script → AttachAliasScript');
    AddMessage('This helper script attaches OStimInflationFWAlias via VMAD\\Aliases directly.');
    AddMessage('');
    AddMessage('Manual fallback (if needed):');
    AddMessage('  1. Expand OStimInflationFW.esp → Quest → OStimInflationFWQuest');
    AddMessage('  2. Expand "Aliases" → "PlayerRef"');
    AddMessage('  3. Right-click "Script" (or VMAD) → Add');
    AddMessage('  4. Set scriptName = OStimInflationFWAlias');
    AddMessage('  5. Add property: Name=Main  Type=Object  Value=' + IntToHex(FormID(qust), 8));
    AddMessage('');
  end;

  if localFormIDHex <> '0x800' then begin
    AddMessage('ACTION REQUIRED — MCM config FormID mismatch.');
    AddMessage('Open Data\MCM\Config\OStimInflationFW\config.json');
    AddMessage('Replace every "0x800" with "' + localFormIDHex + '"');
    AddMessage('');
  end else
    AddMessage('MCM config FormID (0x800) matches — no edit needed.');

  AddMessage('');
  AddMessage('Close xEdit and click Save when prompted.');
  AddMessage('');
  AddMessage('AFTER SAVE — Move the ESP into your mod manager:');
  AddMessage('  SSEEdit saves to: <Skyrim Data folder>\OStimInflationFW.esp');
  AddMessage('  Copy or move that file into the folder your mod manager uses');
  AddMessage('  for the "OStim Inflation Framework NG" mod, then refresh.');
  AddMessage('');

  Result := 0;
end;

function Finalize: integer;
begin
  Result := 0;
end;

end.
