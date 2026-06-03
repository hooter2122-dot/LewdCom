class Abilities_CallReinForcement extends X2Ability config(LewComSettings) dependson(XComGameStateContext_Ability);

var config array<Name> EncounterID_SectoidReinforcementsSpawnM1;
var config array<Name> EncounterID_SectoidReinforcementsSpawnM2;
var config array<Name> EncounterID_SectoidReinforcementsSpawnM3;
var config array<Name> EncounterID_SkirmisherReinforcementsSpawn;
var config int SectoidReinforcementsDelay;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CallSectoidReinforcementsM1());
	Templates.AddItem(CallSectoidReinforcementsM2());
	Templates.AddItem(CallSectoidReinforcementsM3());
	Templates.AddItem(CallSkirmisherReinforcements());

	return Templates;
}

static function X2AbilityTemplate CallSectoidReinforcementsM1()
{
	local X2AbilityTemplate Template;
	local X2AbilityCost_ActionPoints ActionPointCost;
	local X2AbilityCharges Charges;
	local X2AbilityCost_Charges ChargeCost;
	local X2Effect_SectoidReinforcements SectoidReinforcementsEffect;
	local X2AbilityCooldown_LocalAndGlobal  Cooldown;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'CallSectoidReinforcementsM1');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_evac";
	Template.Hostility = eHostility_Defensive;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;

	//Cooldowns
	Cooldown = new class'X2AbilityCooldown_LocalAndGlobal';
	Cooldown.iNumTurns = 4;
	Cooldown.NumGlobalTurns = 2;
	Template.AbilityCooldown = Cooldown;	

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 1;
	ActionPointCost.bConsumeAllPoints = false;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Charges = new class 'X2AbilityCharges';
	Charges.InitialCharges = 20; 
	Template.AbilityCharges = Charges;

	ChargeCost = new class'X2AbilityCost_Charges';
	ChargeCost.NumCharges = 1;
	Template.AbilityCosts.AddItem(ChargeCost);

	Template.AbilityTriggers.AddItem(default.PlayerInputTrigger);

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = SectoidReinforcements_BuildVisualization;
	Template.bShowActivation = true;
	Template.bSkipFireAction = true;
	Template.bFrameEvenWhenUnitIsHidden = true;
	
	SectoidReinforcementsEffect = new class 'X2Effect_SectoidReinforcements';
	SectoidReinforcementsEffect.EncounterID = default.EncounterID_SectoidReinforcementsSpawnM1;
	SectoidReinforcementsEffect.Cooldown = default.SectoidReinforcementsDelay;
	Template.AddShooterEffect(SectoidReinforcementsEffect);
	return Template;
}

static function X2AbilityTemplate CallSectoidReinforcementsM2()
{
	local X2AbilityTemplate Template;
	local X2AbilityCost_ActionPoints ActionPointCost;
	local X2AbilityCharges Charges;
	local X2AbilityCost_Charges ChargeCost;
	local X2Effect_SectoidReinforcements SectoidReinforcementsEffect;
	local X2AbilityCooldown_LocalAndGlobal  Cooldown;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'CallSectoidReinforcementsM2');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_evac";
	Template.Hostility = eHostility_Defensive;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;

	//Cooldowns
	Cooldown = new class'X2AbilityCooldown_LocalAndGlobal';
	Cooldown.iNumTurns = 4;
	Cooldown.NumGlobalTurns = 3;
	Template.AbilityCooldown = Cooldown;	

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 1;
	ActionPointCost.bConsumeAllPoints = false;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Charges = new class 'X2AbilityCharges';
	Charges.InitialCharges = 20; 
	Template.AbilityCharges = Charges;

	ChargeCost = new class'X2AbilityCost_Charges';
	ChargeCost.NumCharges = 1;
	Template.AbilityCosts.AddItem(ChargeCost);

	Template.AbilityTriggers.AddItem(default.PlayerInputTrigger);

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = SectoidReinforcements_BuildVisualization;
	Template.bShowActivation = true;
	Template.bSkipFireAction = true;
	Template.bFrameEvenWhenUnitIsHidden = true;
	
	SectoidReinforcementsEffect = new class 'X2Effect_SectoidReinforcements';
	SectoidReinforcementsEffect.EncounterID = default.EncounterID_SectoidReinforcementsSpawnM2;
	SectoidReinforcementsEffect.Cooldown = default.SectoidReinforcementsDelay;
	Template.AddShooterEffect(SectoidReinforcementsEffect);
	return Template;
}

static function X2AbilityTemplate CallSectoidReinforcementsM3()
{
	local X2AbilityTemplate Template;
	local X2AbilityCost_ActionPoints ActionPointCost;
	local X2AbilityCharges Charges;
	local X2AbilityCost_Charges ChargeCost;
	local X2Effect_SectoidReinforcements SectoidReinforcementsEffect;
	local X2AbilityCooldown_LocalAndGlobal  Cooldown;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'CallSectoidReinforcementsM3');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_evac";
	Template.Hostility = eHostility_Defensive;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;

	//Cooldowns
	Cooldown = new class'X2AbilityCooldown_LocalAndGlobal';
	Cooldown.iNumTurns = 4;
	Cooldown.NumGlobalTurns = 3;
	Template.AbilityCooldown = Cooldown;

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 1;
	ActionPointCost.bConsumeAllPoints = true;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Charges = new class 'X2AbilityCharges';
	Charges.InitialCharges = 20; 
	Template.AbilityCharges = Charges;

	ChargeCost = new class'X2AbilityCost_Charges';
	ChargeCost.NumCharges = 1;
	Template.AbilityCosts.AddItem(ChargeCost);

	Template.AbilityTriggers.AddItem(default.PlayerInputTrigger);

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = SectoidReinforcements_BuildVisualization;
	Template.bShowActivation = true;
	Template.bSkipFireAction = true;
	Template.bFrameEvenWhenUnitIsHidden = true;
	
	SectoidReinforcementsEffect = new class 'X2Effect_SectoidReinforcements';
	SectoidReinforcementsEffect.EncounterID = default.EncounterID_SectoidReinforcementsSpawnM3;
	SectoidReinforcementsEffect.Cooldown = default.SectoidReinforcementsDelay;
	Template.AddShooterEffect(SectoidReinforcementsEffect);
	return Template;
}

static function X2AbilityTemplate CallSkirmisherReinforcements()
{
	local X2AbilityTemplate Template;
	local X2AbilityCost_ActionPoints ActionPointCost;
	local X2AbilityCharges Charges;
	local X2AbilityCost_Charges ChargeCost;
	local X2Effect_SectoidReinforcements SectoidReinforcementsEffect;
	local X2AbilityCooldown_LocalAndGlobal  Cooldown;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'CallSkirmisherReinforcements');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_evac";
	Template.Hostility = eHostility_Defensive;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;

	//Cooldowns
	Cooldown = new class'X2AbilityCooldown_LocalAndGlobal';
	Cooldown.iNumTurns = 3;
	Cooldown.NumGlobalTurns = 2;
	Template.AbilityCooldown = Cooldown;

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 1;
	ActionPointCost.bConsumeAllPoints = true;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Charges = new class 'X2AbilityCharges';
	Charges.InitialCharges = 2; 
	Template.AbilityCharges = Charges;

	ChargeCost = new class'X2AbilityCost_Charges';
	ChargeCost.NumCharges = 1;
	Template.AbilityCosts.AddItem(ChargeCost);

	Template.AbilityTriggers.AddItem(default.PlayerInputTrigger);

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = SectoidReinforcements_BuildVisualization;
	Template.bShowActivation = true;
	Template.bSkipFireAction = true;
	Template.bFrameEvenWhenUnitIsHidden = true;
	
	SectoidReinforcementsEffect = new class 'X2Effect_SectoidReinforcements';
	SectoidReinforcementsEffect.EncounterID = default.EncounterID_SkirmisherReinforcementsSpawn;
	SectoidReinforcementsEffect.Cooldown = default.SectoidReinforcementsDelay;
	Template.AddShooterEffect(SectoidReinforcementsEffect);
	return Template;
}

simulated function SectoidReinforcements_BuildVisualization(XComGameState VisualizeGameState)
{
	local XComGameStateHistory History;
	local XComGameStateContext_Ability  Context;
	local XComGameState_Ability	Ability;
	local StateObjectReference InteractingUnitRef;

	local VisualizationActionMetadata		EmptyTrack;
	local VisualizationActionMetadata		BuildTrack;

	local X2Action_PlayAnimation PlayAnimation;
	local X2Action_PlaySoundAndFlyOver SoundAndFlyover;

	History = `XCOMHISTORY;

	Context = XComGameStateContext_Ability(VisualizeGameState.GetContext());
	InteractingUnitRef = Context.InputContext.SourceObject;

	BuildTrack = EmptyTrack;
	BuildTrack.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
	BuildTrack.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);
	BuildTrack.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);

	Ability = XComGameState_Ability(History.GetGameStateForObjectID(context.InputContext.AbilityRef.ObjectID, 1, VisualizeGameState.HistoryIndex - 1));
	SoundAndFlyOver = X2Action_PlaySoundAndFlyOver(class'X2Action_PlaySoundAndFlyOver'.static.AddToVisualizationTree(BuildTrack, Context, false, BuildTrack.LastActionAdded));
	SoundAndFlyover.SetSoundAndFlyOverParameters(none, Ability.GetMyTemplate().LocFlyOverText, 'None', eColor_Alien);

	PlayAnimation = X2Action_PlayAnimation(class'X2Action_PlayAnimation'.static.AddToVisualizationTree(BuildTrack, Context, false, BuildTrack.LastActionAdded));
	PlayAnimation.Params.AnimName = 'HL_CallReinforcements'; 
	PlayAnimation.bFinishAnimationWait = true;
}
