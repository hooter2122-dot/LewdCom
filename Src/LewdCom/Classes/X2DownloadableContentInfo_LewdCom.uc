class X2DownloadableContentInfo_LewdCom extends X2DownloadableContentInfo config(Lewd);

var config array<name> arrDroneNames;
var config bool AvengerEnableAllAliens;

var config bool ReplaceSectoid;
var config bool ReplaceBerserker;
var config bool ReplaceTheLost;
var config bool ReplaceViper;

// Here's the variables that only involve an ability addition yet, no model changes.
var config bool LewdTroopers;
var config bool LewdMutons;
var config bool LewdSoldiers;
var config bool LewdFaceless;

var config bool LewdAbilitySectoid;
var config bool LewdAbilityBerserker;
var config bool LewdAbilityTheLost; // Attempt to add a config option to let the Lost get in on the action

static event OnLoadedSavedGame()
{
	class'LewdComStrategyCapture'.static.EnsureCampaignStateExists();
}


/// <summary>
/// Called when the player starts a new campaign while this DLC / Mod is installed
/// </summary>
static event InstallNewCampaign(XComGameState StartState)
{
	class'LewdComStrategyCapture'.static.GetOrCreateCampaignState(StartState);
}

static event OnPostTemplatesCreated()
{

	local X2CharacterTemplateManager CharMgr;
	local array<name> TemplateNames;
	local name TemplateName;
	local array<X2DataTemplate> PerDifficulty;
	local X2DataTemplate DataTemplate;
	local X2CharacterTemplate CharTemplate;

	CharMgr = class'X2CharacterTemplateManager'.static.GetCharacterTemplateManager();
	if (CharMgr == none)
		return;

	CharMgr.GetTemplateNames(TemplateNames);

	foreach TemplateNames(TemplateName)
	{
		CharMgr.FindDataTemplateAllDifficulties(TemplateName, PerDifficulty);

		foreach PerDifficulty(DataTemplate)
		{
			CharTemplate = X2CharacterTemplate(DataTemplate);
			if (CharTemplate != none)
				class'AppearanceFromIni'.static.ApplyMatchingRow(CharTemplate);
		}
	}

	EditCharacterTemplates();
	
}

static event OnPreMission(XComGameState NewGameState, XComGameState_MissionSite MissionState)
{
	if (NewGameState != none)
	{
		class'AppearanceFromIni'.static.ApplyXSWeightsInContainer(NewGameState);
		class'AppearanceFromIni'.static.ApplyRandomAppearancesInContainer(NewGameState);
	}
}

static function ApplyWeightsToLostAndAdventInHistory()
{
	class'AppearanceFromIni'.static.ApplyXSWeightsInHistory();
	class'AppearanceFromIni'.static.ApplyRandomAppearancesInHistory();
	class'AppearanceFromIni'.static.ProcessPendingXSWeightVisualSync();
}

static function EditCharacterTemplates()
{

	local X2CharacterTemplateManager CharacterMgr;
	local array<name> TemplateNames;
	local name TemplateName;
	local array<X2DataTemplate> TemplateAllDifficulties;
    local X2CharacterTemplate CharacterTemplate;
	local X2DataTemplate Template;

    CharacterMgr = class'X2CharacterTemplateManager'.static.GetCharacterTemplateManager();
	CharacterMgr.GetTemplateNames(TemplateNames);

	foreach TemplateNames(TemplateName)
    {
        CharacterMgr.FindDataTemplateAllDifficulties(TemplateName, TemplateAllDifficulties);

        foreach TemplateAllDifficulties(Template)
        {
            CharacterTemplate = X2CharacterTemplate(Template);

			if (CharacterTemplate == none)
            	continue;

			if(Left(CharacterTemplate.DataName, 3)=="The")
			{
			// Assume that any Template with a name starting with 'The' is a Lost variant.
				SetupTrooper(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 7)=="Sectoid")
			{
				// Should catch all Sectoid variants
				SetupSectoidAlt(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 9)=="Berserker")
			{
				// Should catch all Berserker variants
				SetupBerserkerAlt(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 3)=="Adv")
			{
				SetupTrooper(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 5)=="Muton")
			{
				// Let the Mutons lewd.
				SetupMuton(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 5)=="Viper"||Left(CharacterTemplate.DataName, 8)=="AshFlame"||Left(CharacterTemplate.DataName, 10)=="Sidewinder"||Left(CharacterTemplate.DataName, 4)=="Naja")
			{
				SetupViper(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 8)=="Spectral")
			{
				// Let the Spectral lewd.
				SetupTrooper(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 7)=="Spectre")
			{
				// Let the Spectre lewd.
				SetupTrooper(CharacterTemplate);
			}
			else if(Left(CharacterTemplate.DataName, 6)=="Shadow")
			{
				// Let the Shadowbind lewd.
				SetupTrooper(CharacterTemplate);
			}
			else if(Right(CharacterTemplate.DataName, 7)=="Civilian")
			{
				// Let the Civilian lewd.
				SetupTrooper(CharacterTemplate);
			}
			else
			{
				switch(CharacterTemplate.DataName)
				{
					case 'Soldier':
						SetupSoldierExpanded(CharacterTemplate);
						break;

					case 'NestCentral':
						SetupSoldierExpanded(CharacterTemplate);
						break;

					case 'Skirmisher':
						SetupSoldierExpanded(CharacterTemplate);
						break;

					case 'Templar':
						SetupSoldierExpanded(CharacterTemplate);
						break;

					case 'Reaper':
						SetupSoldierExpanded(CharacterTemplate);
						break;

					case 'BioZerker': // Don't feel like adding this to the 'if' search above.
						SetupBerserkerAlt(CharacterTemplate);
						break;
					
					case 'Viper':
					case 'Wyvern':
					case 'Boa':
						SetupViper(CharacterTemplate);
						break;

					case 'BioLost':
						SetupTrooper(CharacterTemplate);
						break;

					case 'BioLostBleeder':
						SetupTrooper(CharacterTemplate);
						break;

					case 'PsiZombie':
						SetupTrooper(CharacterTemplate);
						break;

					case 'PsiZombieHuman':
						SetupTrooper(CharacterTemplate);
						break;			

					case 'AdvSkirmisher':
						SetupTrooper(CharacterTemplate);
						break;

					case 'Faceless':
					case 'Shoggoth':
					case 'Shoggoth_Diff_1':
					case 'Shoggoth_Diff_2':
					case 'Shoggoth_Diff_3':
					case 'BioFaceless': // Doesn't work, not sure why.
						SetupFaceless(CharacterTemplate);
						break;
				} // End switch
			} // End else wrapper for switch
        }
    }
	return;
}

static function SetupSoldierExpanded(X2CharacterTemplate Template)
{
	if(default.LewdSoldiers)
	{
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSoldierPkg.Anim.AS_LewdSoldier_F")));
		Template.AdditionalAnimSetsFemale.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSoldierPkg.Anim.AS_LewdSoldier_F")));

		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
	// Post-sex debuff listener (LewdCompleted / LewdInterrupted on bind target); was in LewdComCore SetupSoldier.
    Template.Abilities.AddItem(class'X2Ability_LewdComGeneral'.default.PostLewdName);
}


// Let's see if this works for Advent's grunts.
static function SetupTrooper(X2CharacterTemplate Template)
{
	if(default.LewdTroopers)
	{
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSectoidPkg.Anim.AS_LewdSectoid"))); //Doesn't have a male specific 
		Template.AdditionalAnimSetsFemale.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSectoidPkg.Anim.AS_LewdSectoid"))); // I have no idea if Advent troops come in 'XX' variants, let's see what crashes.
	
		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}

static function SetupSectoidAlt(X2CharacterTemplate Template)
{
	// I could try to catch the other Sectoid variants here and not replace their models, but frankly I'm not so attached to them. Dicks for everyone!
	if(default.ReplaceSectoid)
	{	// Visual replacement only
		Template.strPawnArchetypes[0] = ("LewdSectoidPkg.ARC_GameUnit_LewdSectoid");
	}
	if(default.LewdAbilitySectoid) 
	{	// I can't think of a reason anyone would want to use the dick-enabled Sectoid model without also giving it the Lewd ability, but to keep the same pattern as
		// Separate .ini toggles for model vs ability.
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSectoidPkg.Anim.AS_LewdSectoid")));
		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}

static function SetupViper(X2CharacterTemplate Template)
{
	if(default.ReplaceViper)
	{
		Template.strPawnArchetypes[0] = ("NSFW_Viper_2_0.ARC_GameUnit_Viper");
	}
}

static function SetupBerserkerAlt(X2CharacterTemplate Template)
{
	if(default.ReplaceBerserker)
	{	// Gives them all the new model.
		Template.strPawnArchetypes[0] = ("LewdBerserkerPkg.ARC_GameUnit_LewdBerserker");
	}
	if(default.LewdAbilityBerserker)
	{
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdBerserkerPkg.Anim.AS_LewdBerserker")));
		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}

static function SetupMuton(X2CharacterTemplate Template)
{
	if(default.LewdMutons)
	{	// Let Mutons have fun.
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdBerserkerPkg.Anim.AS_LewdBerserker")));
		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}

// Skeleton for later implementation.
static function SetupFaceless(X2CharacterTemplate Template) 
{
	if(default.LewdFaceless)
	{
		// Give Faceless animations & what-not here.
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdBerserkerPkg.Anim.AS_LewdBerserker")));

		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}


static function SetupTheLost(X2CharacterTemplate Template)
{
	if(default.ReplaceTheLost)
	{
		Template.strPawnArchetypes.Length = 0;
		Template.strPawnArchetypes.AddItem("LewdLostPkg.ARC_GameUnit_LewdTheLost_A");

		// I'm *guessing* that this should give The Lost access to the animation packages used for human soldiers.
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSoldierPkg.Anim.AS_LewdSoldier")));

		// Attempt to give The Lost the ability to lewd. 
		Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
	}
}

static function SetupCivilian(X2CharacterTemplate Template)
{
    if (Template.bIsCivilian)
    {
		Template.AdditionalAnimSets.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSectoidPkg.Anim.AS_LewdSectoid"))); //Doesn't have a male specific 
		Template.AdditionalAnimSetsFemale.AddItem(AnimSet(`CONTENT.RequestGameArchetype("LewdSectoidPkg.Anim.AS_LewdSectoid"))); // I have no idea if Advent troops come in 'XX' variants, let's see what crashes.
        Template.Abilities.AddItem(class'X2Ability_Sex'.default.SexAbilityName);
        Template.Abilities.AddItem('HostileCivilianAutoSex');
    }
}

//-------------- End GameUnit Setup ---------------




//----------------- Exec Events ------------------/


static function GetControlledPawnInfo(out XComGameState_Unit UnitState, out XGUnit UnitVisualizer, out XComUnitPawn UnitPawn) 
{
	local XComTacticalController TacticalController;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController != none)
	{
		UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnit().ObjectID));
		UnitVisualizer = XGUnit(UnitState.GetVisualizer());
		UnitPawn = UnitVisualizer.GetPawn();
	}
}


static function XComGameState_Unit GetSelectedUnitState()
{
	local XComTacticalController TacticalController;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
    if (TacticalController != none)
    {
		return XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnit().ObjectID));
	}
	return none;
}

static function XGUnit GetSelectedUnitVisualizer()
{
  local XComGameState_Unit UnitState;

    UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
	    return XGUnit(UnitState.GetVisualizer());
	}
	return none;
}


static function XComUnitPawn GetSelectedUnitPawn()
{
	local XGUnit UnitVisualizer;

	UnitVisualizer = GetSelectedUnitVisualizer();
    if (UnitVisualizer != none)
    {
		return UnitVisualizer.GetPawn();
	}
	return none;
}


exec function LewdPrintLocation()
{
    local XComGameState_Unit UnitState;
	local XComUnitPawn UnitPawn;
	local XGUnit UnitVisualizer;

    `LOG("MyPrintLocation!");

	GetControlledPawnInfo(UnitState, UnitVisualizer, UnitPawn);
	if(UnitPawn != none) 
	{
		`LOG("MyPrintLocation! UnitPawn");
		`LOG("UnitVisualizerLocation: " @ UnitVisualizer.Location,, 'LogName');
		`LOG("UnitPawnLocation: " @ UnitPawn.Location,, 'LogName');
		`LOG("UnitPawnRotation: " @ UnitPawn.Rotation,, 'LogName');
	}
}



exec function LewdSetClothesRemoved(bool bRemoved)
{
    local XComGameState_Unit UnitState;

    `LOG("MySetClothesRemoved!");

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		class'LewdLib'.static.SetClothesRemoved(bRemoved, UnitState);
    }
}

exec function LewdSetWeaponsHidden(bool bHidden)
{
	local XComGameState_Unit UnitState;

    `LOG("EXEC MySetWeaponsHidden!");

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		class'LewdLib'.static.SetWeaponsHidden(bHidden, UnitState);
    }
}


exec function LewdSetGenderBlend(bool bEnabled)
{
	local XComUnitPawn UnitPawn;

    `LOG("EXEC MySetWeaponsHidden!");

	UnitPawn = GetSelectedUnitPawn();
    if (UnitPawn != none)
    {
		if(bEnabled)
		{
			UnitPawn.GetAnimTreeController().SetGenderBlenderBlendTarget(1.0f,0.0f);
		} 
		else 
		{
			UnitPawn.GetAnimTreeController().SetGenderBlenderBlendTarget(0.0f, 0.0f);
			
			UnitPawn.bSkipIK = false;
			UnitPawn.UpdateAnimations();
			
		}
		//class'LewdLib'.static.SetWeaponsHidden(bHidden, UnitState);
    }
}


exec function LewdDebugEffects()
{
	local XComGameState_Effect EffectStateObject;
	local X2Effect_Persistent kEffect;
	local XComGameState_Unit TargetUnit;
	local XComGameStateHistory History;

	History = `XCOMHISTORY;

	`LOG("MyDebugEffects");
	foreach History.IterateByClassType(class'XComGameState_Effect', EffectStateObject)
	{
		kEffect = EffectStateObject.GetX2Effect();
		TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(EffectStateObject.ApplyEffectParameters.TargetStateObjectRef.ObjectID));

		`LOG("Affected Unit="$TargetUnit.ObjectID @ "EffectStateObject="$EffectStateObject @ kEffect.EffectName @ "EffectStateObjectID="$EffectStateObject.ObjectID @ "TurnsLeft="$EffectStateObject.iTurnsRemaining);
	}
}

exec function LewdDebugActionPoints()
{
    local XComGameState_Unit UnitState;
	local int i;

    `LOG("MyDebugActionPoints!");

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		`LOG("Unit: " @  UnitState.GetMyTemplateName(),, 'LogName');
		for( i = 0; i < UnitState.ActionPoints.Length ; i++ )
		{
			`LOG("ActionPoint: " @  UnitState.ActionPoints[i],, 'LogName');
		}
	}
}




exec function LewdPrintAnimNameForUnitName(name SourceTemplateName, name TargetTemplateName, int AnimIndex = 1, int AnimStage = 1) 
{
	local name AnimName;
	AnimName = class'LewdLib'.static.BuildLewdLoopAnimNameForTemplateName(SourceTemplateName, TargetTemplateName,AnimIndex,AnimStage);
	`LOG("AnimName: " @AnimName);
}


exec function LewdPrintUnitValue(name ValueName) 
{
	local XComGameState_Unit UnitState;
	local UnitValue Value;

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		UnitState.GetUnitValue(ValueName, Value);
		`LOG("" @ValueName @": " @ Value.fValue,, 'LogName');
	}
}

exec function LewdSetUnitValueSex(float Value) 
{
    local XComGameState_Unit UnitState;

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		UnitState.SetUnitFloatValue('SexCount', Value, eCleanup_Never);
	}
}


exec function LewdPrintUnitValueSex() 
{
    local XComGameState_Unit UnitState;
	local UnitValue Value;

	UnitState = GetSelectedUnitState();
    if (UnitState != none)
    {
		UnitState.GetUnitValue('SexCount', Value);
		`LOG("Sex Count: " @ Value.fValue,, 'LogName');
	}
}

exec function LewdPrintAllAnims() 
{
	local array<LEWDAnimInfo> AnimInfos;
	local int i;

	AnimInfos = class'LewdLib'.default.LewdAnims;

	`LOG("LewdPrintAllAnims()",, 'LogName');

	for(i = 0; i < AnimInfos.Length; i++)
	{
		PrintAnimInfo(AnimInfos[i]);
	}
}

exec function LewdPrintAllAnimsForAlien(name AlienName) 
{
	local array<LEWDAnimInfo> AnimInfos;
	local int i;

	AnimInfos = class'LewdLib'.static.GetAllLewdAnimInfosForAlienName(AlienName);

	`LOG("LewdPrintAllAnimsForAlien()",, 'LogName');

	for(i = 0; i < AnimInfos.Length; i++)
	{
		PrintAnimInfo(AnimInfos[i]);
	}
}

function PrintAnimInfo(LEWDAnimInfo AnimInfo)
{
	local int j;

	`LOG("Begin: " @ AnimInfo.SourceBeginAnim @ " : " @ AnimInfo.TargetBeginAnim,, 'LogName');
	for(j = 0; j < AnimInfo.SourceLoopAnims.Length; j++)
	{
		`LOG("Transition" @ j @ ": " @ AnimInfo.SourceLoopAnims[j].TransitionAnim @ " : " @ AnimInfo.TargetLoopAnims[j].TransitionAnim,, 'LogName');
		`LOG("Loop" @ j @ ": " @ AnimInfo.SourceLoopAnims[j].LoopAnim @ " : " @ AnimInfo.TargetLoopAnims[j].LoopAnim,, 'LogName');
	}
	`LOG("End: "   @ AnimInfo.SourceEndAnim  @ " : " @ AnimInfo.TargetEndAnim,, 'LogName');
}
