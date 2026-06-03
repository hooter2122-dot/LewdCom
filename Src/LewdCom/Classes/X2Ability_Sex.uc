class X2Ability_Sex extends X2Ability
	config(GameData_SoldierSkills);

var config bool LewdTargetsFemale;
var config bool LewdTargetsMale;
var config bool LewdIgnoresFriendlies;

var name BindSustainedEffectName;
var name GetOverHereAbilityName;
var name SexAbilityName;
var name EndSexAbilityName;
var name EndSexActionPoint;
var name LewdBindActionPointType;

var name LewdSourceAnimLoopName;
var name LewdTargetAnimLoopName;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateSexAbility(default.SexAbilityName));
	Templates.AddItem(CreateBindSustainedAbility());
	Templates.AddItem(CreateEndBindAbility());
	Templates.AddItem(CreatePostLewdPanicAbility());

	return Templates;
}


static function X2AbilityTemplate CreateSexAbility(name AbilityName, name SustainedAbilityName='LewdBindSustained')
{
	local X2AbilityTemplate                 Template;
	local X2AbilityCost_ActionPoints        ActionPointCost;
	local X2Condition_UnitProperty          UnitPropertyCondition;
	local X2Condition_UnitEffects           UnitEffectsCondition;
	local X2Condition_Gender				UnitGenderCondition;
	local X2Condition_UnitType				UnitTypeCondition;
	local X2AbilityCooldown                 Cooldown;
	local X2AbilityTarget_MovingMelee       MeleeTarget;
	local X2Effect_LewdBoundStatus			BoundEffect;
	local X2Effect_LewdBindSustained        SustainedEffect;
	local X2Effect_TurnStartActionPoints    ActionPointsEffect;
	local X2Effect_TurnStartActionPoints	TargetActionPointsEffect;
	local X2AbilityTrigger_EventListener	AlertTrigger;

	local bool bIsInfinite;
	local int myNumTurns;

	bIsInfinite = false;
	myNumTurns = 3; // Ends on the fourth turn

	`CREATE_X2ABILITY_TEMPLATE(Template, AbilityName);
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_viper_bind";

	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_AlwaysShow;
	Template.Hostility = eHostility_Offensive;//eHostility_Neutral;

	Template.AbilityTriggers.AddItem(new class'X2AbilityTrigger_PlayerInput');
	Template.AbilityTriggers.AddItem(new class'X2AbilityTrigger_EndOfMove');
	Template.AdditionalAbilities.AddItem(SustainedAbilityName);
	Template.AdditionalAbilities.AddItem(default.EndSexAbilityName);

	// Cost one, but consume all
	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 0;
	ActionPointCost.bConsumeAllPoints = true;
	ActionPointCost.AllowedTypes.AddItem(class'X2CharacterTemplateManager'.default.StandardActionPoint);
	ActionPointCost.AllowedTypes.AddItem(class'X2CharacterTemplateManager'.default.GOHBindActionPoint);
	Template.AbilityCosts.AddItem(ActionPointCost);

	Cooldown = new class'X2AbilityCooldown';
	Cooldown.iNumTurns = myNumTurns + 1 ;
	Template.AbilityCooldown = Cooldown;

	Template.AbilityToHitCalc = new class'X2AbilityToHitCalc_DeadEye';

	// Source cannot be dead
	UnitPropertyCondition = new class'X2Condition_UnitProperty';
	UnitPropertyCondition.ExcludeDead = true;
	Template.AbilityShooterConditions.AddItem(UnitPropertyCondition);
	Template.AddShooterEffectExclusions();

	// The Target must be alive and a humanoid
	UnitPropertyCondition = new class'X2Condition_UnitProperty';
	UnitPropertyCondition.ExcludeDead = true;
	UnitPropertyCondition.ExcludeRobotic = true;
	UnitPropertyCondition.ExcludeAlien = true;
	UnitPropertyCondition.ExcludeCivilian = false;// true; 
	
	UnitPropertyCondition.ExcludeFriendlyToSource = default.LewdIgnoresFriendlies; // Remove, used for debugging. Was originally hardcoded 'false' in LewdComCore

	Template.AbilityTargetConditions.AddItem(UnitPropertyCondition);

	// Add the special soldiers, they would require special handling. So TODO
	UnitTypeCondition = new class'X2Condition_UnitType';
	UnitTypeCondition.ExcludeTypes.AddItem('SkirmisherSoldier');
	UnitTypeCondition.ExcludeTypes.AddItem('ReaperSoldier');
	UnitTypeCondition.ExcludeTypes.AddItem('TemplarSoldier');
	Template.AbilityTargetConditions.AddItem(UnitTypeCondition);


	// The Target cannot already be bound
	UnitEffectsCondition = new class'X2Condition_UnitEffects';
	UnitEffectsCondition.AddExcludeEffect(class'X2AbilityTemplateManager'.default.BoundName, 'AA_UnitIsBound');
	UnitEffectsCondition.AddExcludeEffect(class'X2Ability_CarryUnit'.default.CarryUnitEffectName, 'AA_CarryingUnit');
	UnitEffectsCondition.AddExcludeEffect(class'X2Effect_PersistentVoidConduit'.default.EffectName, 'AA_UnitIsBound');
	UnitEffectsCondition.AddExcludeEffect(class'X2Effect_LewdBoundStatus'.default.EffectName, 'AA_UnitIsBound'); // Lewd bound
	// Disabled grace-period blocker: post-lewd effect timing changes can prevent AI from selecting sex again.


	Template.AbilityTargetConditions.AddItem(UnitEffectsCondition);

	// Set which genders are targetable
	UnitGenderCondition = new class'X2Condition_Gender';
	UnitGenderCondition.TargetFemale = default.LewdTargetsFemale;
	UnitGenderCondition.TargetMale = default.LewdTargetsMale;
	Template.AbilityTargetConditions.AddItem(UnitGenderCondition);

	// Targeting is melee
	MeleeTarget = new class'X2AbilityTarget_MovingMelee';
	MeleeTarget.MovementRangeAdjustment = 1; // Takes one point for the movement (2 only allows adjacent to be targeted)
	Template.AbilityTargetStyle = MeleeTarget;
	Template.TargetingMethod = class'X2TargetingMethod_MeleePath';

	// Target visibility condition
	Template.AbilityTargetConditions.AddItem(default.MeleeVisibilityCondition);
	Template.AbilityTriggers.AddItem(new class'X2AbilityTrigger_PlayerInput');
	Template.AbilityTriggers.AddItem(new class'X2AbilityTrigger_EndOfMove');




	// Add to the target the sustained sex effect
	SustainedEffect = new class'X2Effect_LewdBindSustained';
	SustainedEffect.SustainedAbilityName = SustainedAbilityName;
	SustainedEffect.FragileAmount = 100; //default.BIND_FRAGILE_AMOUNT;
	SustainedEffect.EffectName = default.BindSustainedEffectName; 
	SustainedEffect.bRemoveWhenTargetDies = true;
	SustainedEffect.EffectRemovedSourceVisualizationFn	= SexEndSource_BuildVisualization;
	SustainedEffect.EffectRemovedVisualizationFn		= SexEndTarget_BuildVisualization;
	SustainedEffect.BuildPersistentEffect(myNumTurns, bIsInfinite, true, false, eGameRule_PlayerTurnBegin);
	SustainedEffect.RegisterAdditionalEventsLikeImpair.AddItem('AffectedByStasis');
	SustainedEffect.RegisterAdditionalEventsLikeImpair.AddItem('StunStrikeActivated');
	SustainedEffect.bBringRemoveVisualizationForward = true;

	// Since this will also be a sustained ability, only put the bound status on the target for one round
	BoundEffect = class'X2Effect_LewdBoundStatus'.static.CreateSexBoundStatusEffect(1, true, true);
	//BoundEffect.CustomIdleOverrideAnim = ''; // default.LewdTargetAnimLoopName;  // THIS IS THE LOOPING ANIM  || Moved to X2Effect_LewdBoundStatus visualtick function  (if not '' then x2action_persisteneffect always use what's set here)
	Template.AddTargetEffect(BoundEffect);
	SustainedEffect.EffectsToRemoveFromTarget.AddItem(BoundEffect.EffectName); // This target effect needs to be set as a child on the sustain effect
	//

	// The shooter is also bound
	BoundEffect = class'X2Effect_LewdBoundStatus'.static.CreateSexBoundStatusEffect(1, true, false);
	//BoundEffect.CustomIdleOverrideAnim = ''; //default.LewdSourceAnimLoopName; // THIS IS THE LOOPING ANIM || Moved to X2Effect_LewdBoundStatus visualtick function (if  not '' then x2action_persisteneffect always use what's set here)
	Template.AddShooterEffect(BoundEffect);
	SustainedEffect.EffectsToRemoveFromSource.AddItem(BoundEffect.EffectName); 	// This source effect needs to be set as a child on the sustain effect
	//


	// Add action point to remove binding
	ActionPointsEffect = new class'X2Effect_TurnStartActionPoints';
	ActionPointsEffect.ActionPointType = default.EndSexActionPoint;
	ActionPointsEffect.NumActionPoints = 0;
	ActionPointsEffect.bInfiniteDuration = true;
	ActionPointsEffect.EffectName = 'LewdActionPointGrant';
	Template.AddShooterEffect(ActionPointsEffect);
	SustainedEffect.EffectsToRemoveFromSource.AddItem(ActionPointsEffect.EffectName); 	// This source effect needs to be set as a child on the sustain effect
	//

	
	// Remove 10 stndard action points, hopefully that should be all
	ActionPointsEffect = new class'X2Effect_TurnStartActionPoints';
	ActionPointsEffect.ActionPointType = class'X2CharacterTemplateManager'.default.StandardActionPoint;
	ActionPointsEffect.NumActionPoints = 10;
	ActionPointsEffect.bInfiniteDuration = true;
	ActionPointsEffect.bActionPointsRemoved = true;
	ActionPointsEffect.EffectName = 'LewdActionPointRemove';
	Template.AddShooterEffect(ActionPointsEffect);
	SustainedEffect.EffectsToRemoveFromSource.AddItem(ActionPointsEffect.EffectName); 	// This source effect needs to be set as a child on the sustain effect
	
	//  Remove 10 standard action points from TARGET (force skip turn)
	TargetActionPointsEffect = new class'X2Effect_TurnStartActionPoints';
	TargetActionPointsEffect.ActionPointType = class'X2CharacterTemplateManager'.default.StandardActionPoint;
	TargetActionPointsEffect.NumActionPoints = 10;
	TargetActionPointsEffect.bInfiniteDuration = true;
	TargetActionPointsEffect.bActionPointsRemoved = true;
	TargetActionPointsEffect.EffectName = 'LewdTargetActionPointRemove';

	Template.AddTargetEffect(TargetActionPointsEffect);
	SustainedEffect.EffectsToRemoveFromTarget.AddItem(TargetActionPointsEffect.EffectName);

	// All child effects to the sustained effect have been added, submit
	Template.AddTargetEffect(SustainedEffect);

	//Template.BuildNewGameStateFn  = TypicalAbility_BuildGameState;
	Template.BuildNewGameStateFn  = TypicalMoveEndAbility_BuildGameState;
	Template.BuildInterruptGameStateFn = TypicalMoveEndAbility_BuildInterruptGameState;
	Template.BuildVisualizationFn = Sex_BuildVisualization;
	//Template.BuildVisualizationFn = TypicalAbility_BuildVisualization;
	Template.BuildAffectedVisualizationSyncFn = Sex_BuildAffectedVisualization; // USED ON LOAD ONLY it seems like
	Template.CinescriptCameraType = "Viper_Bind";

	Template.LostSpawnIncreasePerUse = class'X2AbilityTemplateManager'.default.MeleeLostSpawnIncreasePerUse;

	Template.bFrameEvenWhenUnitIsHidden = true;
	//Template.bSkipFireAction = true;
	Template.bSkipMoveStop = false;

	AlertTrigger = new class'X2AbilityTrigger_EventListener';
	AlertTrigger.ListenerData.EventID = 'UnitSeesEnemy';
	AlertTrigger.ListenerData.Deferral = ELD_OnStateSubmitted;
	AlertTrigger.ListenerData.EventFn = class'XComGameState_Ability'.static.AbilityTriggerEventListener_Self;

	Template.AbilityTriggers.AddItem(AlertTrigger);

	return Template;
}

simulated function Sex_BuildVisualization(XComGameState VisualizeGameState)
{
	local XComGameStateHistory			History;
	local XComGameStateVisualizationMgr VisualizationMgr;

	local XComGameStateContext_Ability  Context;
	local X2AbilityTemplate				AbilityTemplate;
	local StateObjectReference          InteractingUnitRef;
	local X2Action_PlaySoundAndFlyOver  FlyOver;

	local VisualizationActionMetadata			EmptyTrack;
	local VisualizationActionMetadata			ActionMetadata;

	//indices
	local int	TrackIndex;

	//Tree metadata
	local VisualizationActionMetadata   InitData; // Just empty
	local VisualizationActionMetadata   BuildData; // used for building following units visualization

	local int                           EffectIndex;

	local X2VisualizerInterface         TargetVisualizerInterface;
	local bool                          bIsContextHit;

	local X2Action_ExitCover				ExitCoverAction;
	local X2Action_Delay					MoveDelay;
	local X2Action_MoveEnd					MoveEnd;

	local X2Action							AddedAction;

	History = `XCOMHISTORY;
	VisualizationMgr = `XCOMVISUALIZATIONMGR;

	class'LewdLib'.static.LogActivity("Sex_BuildVisualization fired.");

	Context = XComGameStateContext_Ability(VisualizeGameState.GetContext());
	AbilityTemplate = class'XComGameState_Ability'.static.GetMyTemplateManager().FindAbilityTemplate(Context.InputContext.AbilityTemplateName);

	if( Context.InterruptionStatus == eInterruptionStatus_Interrupt )
	{
		return; // Only visualize InterruptionStatus eInterruptionStatus_None or eInterruptionStatus_Resume, if eInterruptionStatus_Interrupt then the Viper was killed (or removed)
	}

	bIsContextHit = Context.IsResultContextHit();   // If this missed, there is no need to display animations


	//****************************************************************************************
	//Configure the visualization track for the shooter
	//****************************************************************************************
	InteractingUnitRef = Context.InputContext.SourceObject;
	ActionMetadata = EmptyTrack;
	ActionMetadata.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
	ActionMetadata.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);
	ActionMetadata.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);


	
	///////////
	// Movement
	if(Context.InputContext.MovementPaths.Length > 0 )
	{
		ExitCoverAction = X2Action_ExitCover(class'X2Action_ExitCover'.static.AddToVisualizationTree(ActionMetadata, Context));
		ExitCoverAction.bSkipExitCoverVisualization = AbilityTemplate.bSkipExitCoverWhenFiring;

		// if this ability has a built in move, do it right before we do the fire action
		if(Context.InputContext.MovementPaths.Length > 0)
		{			
			// note that we skip the stop animation since we'll be doing our own stop with the end of move attack
			class'X2VisualizerHelpers'.static.ParsePath(Context, ActionMetadata, AbilityTemplate.bSkipMoveStop);

			//  add paths for other units moving with us (e.g. gremlins moving with a move+attack ability)
			if (Context.InputContext.MovementPaths.Length > 1)
			{
				for (TrackIndex = 1; TrackIndex < Context.InputContext.MovementPaths.Length; ++TrackIndex)
				{
					BuildData = InitData;
					BuildData.StateObject_OldState = History.GetGameStateForObjectID(Context.InputContext.MovementPaths[TrackIndex].MovingUnitRef.ObjectID);
					BuildData.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(Context.InputContext.MovementPaths[TrackIndex].MovingUnitRef.ObjectID);
					MoveDelay = X2Action_Delay(class'X2Action_Delay'.static.AddToVisualizationTree(BuildData, Context));
					MoveDelay.Duration = class'X2Ability_DefaultAbilitySet'.default.TypicalMoveDelay;
					class'X2VisualizerHelpers'.static.ParsePath(Context, BuildData, AbilityTemplate.bSkipMoveStop);	
				}
			}

			MoveEnd = X2Action_MoveEnd(VisualizationMgr.GetNodeOfType(VisualizationMgr.BuildVisTree, class'X2Action_MoveEnd', ActionMetadata.VisualizeActor));
			if(MoveEnd == none) 
			{
				class'LewdLib'.static.LogActivity("Sex_BuildVisualization: MoveEnd action missing.");
			}
		}
		else
		{
			//If we were interrupted, insert a marker node for the interrupting visualization code to use. In the move path version above, it is expected for interrupts to be 
			//done during the move.
			if (Context.InterruptionStatus != eInterruptionStatus_None)
			{
				//Insert markers for the subsequent interrupt to insert into
				class'X2Action'.static.AddInterruptMarkerPair(ActionMetadata, Context, ExitCoverAction);
			}
		}
	}
	
	/////////

	if(bIsContextHit)
	{
		// The binding
		SexSourceAnimationVisualization(ActionMetadata, Context);  

		// Then the effects
		for( EffectIndex = 0; EffectIndex < AbilityTemplate.AbilityShooterEffects.Length; ++EffectIndex )
		{
			AbilityTemplate.AbilityShooterEffects[EffectIndex].AddX2ActionsForVisualization(VisualizeGameState, ActionMetadata, Context.FindShooterEffectApplyResult(AbilityTemplate.AbilityShooterEffects[EffectIndex]));
		}
	}
	
	// Shows the MISS popup
	if( !bIsContextHit && (AbilityTemplate.LocMissMessage != "") )
	{
		FlyOver = X2Action_PlaySoundAndFlyOver(class'X2Action_PlaySoundAndFlyover'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
		FlyOver.SetSoundAndFlyOverParameters(None, AbilityTemplate.LocMissMessage, '', eColor_Bad);
	}

	//****************************************************************************************
	//Configure the visualization track for the target
	//****************************************************************************************
	if( bIsContextHit )
	{
		InteractingUnitRef = Context.InputContext.PrimaryTarget;
		ActionMetadata = EmptyTrack;
		ActionMetadata.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
		ActionMetadata.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);
		ActionMetadata.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);

		//Add animation to vistrack
		SexTargetAnimationVisualization(ActionMetadata, Context);

		for(EffectIndex = 0; EffectIndex < AbilityTemplate.AbilityTargetEffects.Length; ++EffectIndex)  
		{
			//
			AbilityTemplate.AbilityTargetEffects[EffectIndex].AddX2ActionsForVisualization(VisualizeGameState, ActionMetadata, Context.FindTargetEffectApplyResult(AbilityTemplate.AbilityTargetEffects[EffectIndex]));
		}

		TargetVisualizerInterface = X2VisualizerInterface(ActionMetadata.VisualizeActor);
		if( TargetVisualizerInterface != none )
		{
			//Allow the visualizer to do any custom processing based on the new game state. For example, units will create a death action when they reach 0 HP.
			TargetVisualizerInterface.BuildAbilityEffectsVisualization(VisualizeGameState, ActionMetadata);
		}

	}
	//****************************************************************************************

	//****************************************************************************************
	//Configure the visualization tracks for the environment
	//****************************************************************************************

	if( bIsContextHit)
	{
		//BindEnvironmentDamageVisualization(Context, Context, AbilityTemplate);
	}
}

// Unit can be either source or target
static function name GetLewdAnimLoopNameForUnit(XComGameState_Unit Unit, bool bForSourceUnit)
{
	local XComGameState_Effect BindEffectState;
	local XComGameState_Unit SourceUnit;
	local name AnimName;
	
	BindEffectState = Unit.GetUnitAffectedByEffectState( class'X2Effect_LewdBoundStatus'.default.EffectName);

	SourceUnit = BindEffectState.GetSourceUnitAtTimeOfApplication(); // The attacker
	AnimName = class'LewdLib'.static.GetLewdAnimLoopNameForUnit(SourceUnit, bForSourceUnit, 0, BindEffectState.FullTurnsTicked);
	return AnimName;
}


static simulated function SexSourceAnimationVisualization(out VisualizationActionMetadata ActionMetadata, XComGameStateContext Context, bool bSyncAction = false)
{
	local X2Action_PersistentEffect PersistentEffectAction;
	local XComGameStateContext_Ability AbilityContext;
	local Actor PartnerVisualizer;
	local XComGameState_Unit SourceUnit;
	local Array<X2Action> ParentActions;
	
	AbilityContext = XComGameStateContext_Ability(Context);
	PartnerVisualizer = GetPartnerVisualizer(ActionMetadata, AbilityContext);

	if( PartnerVisualizer != None && ActionMetadata.AdditionalVisualizeActors.Length == 0 )
	{
		ActionMetadata.AdditionalVisualizeActors.AddItem(PartnerVisualizer);
	}
	 
	if(ActionMetadata.LastActionAdded != none) 
	{
		ParentActions.AddItem(ActionMetadata.LastActionAdded);
	}

	class'X2Action_SexBegin'.static.AddToVisualizationTree(ActionMetadata, Context, false, None, ParentActions);


	SourceUnit = XComGameState_Unit(ActionMetadata.StateObject_NewState);
	
	PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
	PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(SourceUnit, true);
}





static simulated function SexTargetAnimationVisualization(out VisualizationActionMetadata ActionMetadata, XComGameStateContext Context)
{
	local X2Action_PersistentEffect		PersistentEffectAction;
	local XComGameState_Unit TargetUnit;

	TargetUnit = XComGameState_Unit(ActionMetadata.StateObject_NewState);

	PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
	PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(TargetUnit, false);
}

static simulated function BindEnvironmentDamageVisualization(XComGameStateContext Context, XComGameStateContext_Ability BindContext, X2AbilityTemplate AbilityTemplate)
{
	local XComGameState_EnvironmentDamage EnvironmentDamageEvent;
	local int EffectIndex;
	local XComGameState VisualizeGameState;
	local VisualizationActionMetadata EmptyTrack;
	local VisualizationActionMetadata ActionMetadata;

	VisualizeGameState = BindContext.AssociatedState;

	foreach VisualizeGameState.IterateByClassType(class'XComGameState_EnvironmentDamage', EnvironmentDamageEvent)
	{
		ActionMetadata = EmptyTrack;
		ActionMetadata.VisualizeActor = none;
		ActionMetadata.StateObject_NewState = EnvironmentDamageEvent;
		ActionMetadata.StateObject_OldState = EnvironmentDamageEvent;

		for( EffectIndex = 0; EffectIndex < AbilityTemplate.AbilityTargetEffects.Length; ++EffectIndex )
		{
			AbilityTemplate.AbilityTargetEffects[EffectIndex].AddX2ActionsForVisualization(VisualizeGameState, ActionMetadata, 'AA_Success');
		}
	}
}

static function X2AbilityTemplate CreateBindSustainedAbility(name AbilityName='LewdBindSustained')
{
	local X2AbilityTemplate                 Template;
	local X2AbilityTrigger_SustainedEffect  InputTrigger;
	local X2Condition_UnitEffectsWithAbilitySource UnitEffectsCondition;
	local X2AbilityTarget_Single            SingleTarget;
	local X2Effect_GrantActionPoints        ActionPointsEffect;
	//local X2Effect_ApplyWeaponDamage        PhysicalDamageEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, AbilityName);
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_viper_bind";

	Template.bDontDisplayInAbilitySummary = true;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Offensive;

	Template.AbilityToHitCalc = default.DeadEye;

	// This ability is only valid if this unit is currently binding the target
	UnitEffectsCondition = new class'X2Condition_UnitEffectsWithAbilitySource';
	UnitEffectsCondition.AddRequireEffect(default.BindSustainedEffectName, 'AA_UnitIsBound');
	Template.AbilityTargetConditions.AddItem(UnitEffectsCondition);

	// May only target a single unit
	SingleTarget = new class'X2AbilityTarget_Single';
	Template.AbilityTargetStyle = SingleTarget;

	InputTrigger = new class'X2AbilityTrigger_SustainedEffect';
	Template.AbilityTriggers.AddItem(InputTrigger);


	// The shooter gets a free point that can be used to end the bind
	ActionPointsEffect = new class'X2Effect_GrantActionPoints';
	ActionPointsEffect.NumActionPoints = 0;
	ActionPointsEffect.PointType = class'X2CharacterTemplateManager'.default.EndBindActionPoint;
	Template.AddShooterEffect(ActionPointsEffect);


	Template.bSkipFireAction = true;
	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = BindSustained_BuildVisualization;

	Template.LostSpawnIncreasePerUse = class'X2AbilityTemplateManager'.default.MeleeLostSpawnIncreasePerUse;
	Template.bFrameEvenWhenUnitIsHidden = true;

	return Template;
}

simulated function BindSustained_BuildVisualization(XComGameState VisualizeGameState)
{
	local XComGameStateHistory			History;
	local XComGameStateContext_Ability  Context;
	local StateObjectReference          InteractingUnitRef;
	local bool                          bTargetIsDead;
	local int                           i;

	local VisualizationActionMetadata        EmptyTrack;
	local VisualizationActionMetadata        ActionMetadata;

	History = `XCOMHISTORY;

	Context = XComGameStateContext_Ability(VisualizeGameState.GetContext());

	//Configure the visualization track for the target
	//****************************************************************************************
	ActionMetadata = EmptyTrack;
	InteractingUnitRef = Context.InputContext.PrimaryTarget;
	ActionMetadata.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
	ActionMetadata.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);
	ActionMetadata.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);

	bTargetIsDead = XComGameState_Unit(ActionMetadata.StateObject_NewState).IsDead() || XComGameState_Unit(ActionMetadata.StateObject_NewState).bBleedingOut;

	if( bTargetIsDead )
	{
		class'X2Action_WaitForAbilityEffect'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded);
	}

	for( i = 0; i < Context.ResultContext.TargetEffectResults.Effects.Length; ++i )
	{
		Context.ResultContext.TargetEffectResults.Effects[i].AddX2ActionsForVisualization(VisualizeGameState, ActionMetadata, Context.ResultContext.TargetEffectResults.ApplyResults[i]);
	}

	if( bTargetIsDead )
	{
		class'X2Action_Death'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded);
	}

	//****************************************************************************************
}

static function X2AbilityTemplate CreateEndBindAbility()
{
	local X2AbilityTemplate                 Template;
	local X2AbilityCost_ActionPoints        ActionPointCost;
	local X2Condition_UnitEffectsWithAbilitySource UnitEffectsCondition;
	local X2AbilityTrigger_PlayerInput      InputTrigger;
	local X2AbilityTarget_Single            SingleTarget;
	local X2Effect_RemoveEffects            RemoveEffects;
	//local X2Condition_UnitProperty          UnitPropertyCondition;

	`CREATE_X2ABILITY_TEMPLATE(Template, default.EndSexAbilityName);
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_viper_bind";

	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_ShowIfAvailable;
	Template.Hostility = eHostility_Offensive;

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.iNumPoints = 1;
	ActionPointCost.AllowedTypes.Length = 0;
	ActionPointCost.AllowedTypes.AddItem(default.EndSexActionPoint);
	Template.AbilityCosts.AddItem(ActionPointCost);

	Template.AbilityToHitCalc = default.DeadEye;

	// This ability is only valid if this unit is currently binding the target
	UnitEffectsCondition = new class'X2Condition_UnitEffectsWithAbilitySource';
	UnitEffectsCondition.AddRequireEffect(default.BindSustainedEffectName, 'AA_UnitIsBound');
	Template.AbilityTargetConditions.AddItem(UnitEffectsCondition);
	

	SingleTarget = new class'X2AbilityTarget_Single';
	Template.AbilityTargetStyle = SingleTarget;

	InputTrigger = new class'X2AbilityTrigger_PlayerInput';
	Template.AbilityTriggers.AddItem(InputTrigger);

	// Remove the bind/bound effects from the Target
	RemoveEffects = new class'X2Effect_RemoveEffects';
	RemoveEffects.EffectNamesToRemove.AddItem(default.BindSustainedEffectName);
	Template.AddTargetEffect(RemoveEffects);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = SexEnd_BuildVisualization;
//BEGIN AUTOGENERATED CODE: Template Overrides 'EndBind'
	Template.bFrameEvenWhenUnitIsHidden = true;
//END AUTOGENERATED CODE: Template Overrides 'EndBind'

	return Template;
}

simulated function SexEnd_BuildVisualization(XComGameState VisualizeGameState)
{
	local XComGameStateHistory			History;
	local XComGameStateContext_Ability  Context;
	local StateObjectReference          InteractingUnitRef;
	

	local VisualizationActionMetadata        EmptyTrack;
	local VisualizationActionMetadata        ActionMetadata;

	History = `XCOMHISTORY;

	Context = XComGameStateContext_Ability(VisualizeGameState.GetContext());

	//Configure the visualization track for the shooter
	//****************************************************************************************
	ActionMetadata = EmptyTrack;
	InteractingUnitRef = Context.InputContext.SourceObject;
	ActionMetadata.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);
	ActionMetadata.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
	ActionMetadata.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);

	SexEndSource_BuildVisualization(VisualizeGameState, ActionMetadata, 'AA_Success');
		//****************************************************************************************

	//Configure the visualization track for the target
	//****************************************************************************************
	ActionMetadata = EmptyTrack;
	InteractingUnitRef = Context.InputContext.PrimaryTarget;
	ActionMetadata.StateObject_OldState = History.GetGameStateForObjectID(InteractingUnitRef.ObjectID, eReturnType_Reference, VisualizeGameState.HistoryIndex - 1);
	ActionMetadata.StateObject_NewState = VisualizeGameState.GetGameStateForObjectID(InteractingUnitRef.ObjectID);
	ActionMetadata.VisualizeActor = History.GetVisualizer(InteractingUnitRef.ObjectID);

	SexEndTarget_BuildVisualization(VisualizeGameState, ActionMetadata, 'AA_Success');
		//****************************************************************************************
}


// Called from when EndBind ability OR when sustained bind is removed 
simulated function SexEndSource_BuildVisualization(XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata, const name EffectApplyResult)
{
	local XComGameStateHistory			History;
	local XComGameState_Effect          BindSustainedEffectState;
	local XComGameState_Unit            OldUnitState, BindTarget;
	local X2Action_SexEnd				SexEndAction;
	local XComGameStateContext			Context;

	History = `XCOMHISTORY;
	class'LewdLib'.static.LogActivity("SexEndSource_BuildVisualization fired.");
	if (ActionMetadata.VisualizeActor != None)
	{
		Context = VisualizeGameState.GetContext( );

		OldUnitState = XComGameState_Unit(ActionMetadata.StateObject_OldState);
		BindSustainedEffectState = OldUnitState.GetUnitApplyingEffectState(default.BindSustainedEffectName);
		`assert(BindSustainedEffectState != none);
		BindTarget = XComGameState_Unit(History.GetGameStateForObjectID(BindSustainedEffectState.ApplyEffectParameters.TargetStateObjectRef.ObjectID));
		`assert(BindTarget != none);

		if( BindTarget.IsDead() || BindTarget.IsBleedingOut() || BindTarget.IsUnconscious() )
		{
			// The target is dead, wait for it to die and inform the source
			class'X2Action_WaitForAbilityEffect'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded);
		}
		else
		{
			SexEndAction = X2Action_SexEnd(class'X2Action_SexEnd'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
			SexEndAction.PartnerUnitRef = BindSustainedEffectState.ApplyEffectParameters.TargetStateObjectRef;
		}
	}
}

// Called from when EndBind ability OR when sustained bind is removed 
simulated function SexEndTarget_BuildVisualization(XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata, const name EffectApplyResult)
{	
	local XComGameState_Effect          BindSustainedEffectState;
	local XComGameState_Unit            OldUnitState;
	local XComGameState_Unit			NewUnitState;

	local X2Action_SexEnd				SexEndAction;
	local XComGameStateContext			Context;	


	class'LewdLib'.static.LogActivity("SexEndTarget_BuildVisualization fired.");
	
	if(ActionMetadata.VisualizeActor != None)
	{
		Context = VisualizeGameState.GetContext();

		NewUnitState = XComGameState_Unit(ActionMetadata.StateObject_NewState);
		if( NewUnitState.IsDead() || NewUnitState.IsBleedingOut() || NewUnitState.IsUnconscious() )
		{
			OldUnitState = XComGameState_Unit(ActionMetadata.StateObject_OldState);
			BindSustainedEffectState = OldUnitState.GetUnitAffectedByEffectState(default.BindSustainedEffectName);
			`assert(BindSustainedEffectState != none);

			SexEndAction = X2Action_SexEnd(class'X2Action_SexEnd'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
			SexEndAction.PartnerUnitRef = BindSustainedEffectState.ApplyEffectParameters.SourceStateObjectRef;
		}
	}
}




// This is run when loaded
static simulated function Sex_BuildAffectedVisualization(name EffectName, XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata )
{
	local XComGameState_Unit UnitState;
	local XComGameState_Effect BindEffectState;
	local X2Effect_LewdBoundStatus LewdBoundStatusEffect;
	local VisualizationActionMetadata TargetMetadata;
	local XComGameStateHistory History;

	History = `XCOMHISTORY;


	if( EffectName == class'X2Effect_LewdBoundStatus'.default.EffectName )
	{
		`redscreen("Sex_BuildAffectedVisualizationSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS",, 'LogName');

		UnitState = XComGameState_Unit(ActionMetadata.StateObject_NewState);
		BindEffectState = UnitState.GetUnitAffectedByEffectState(EffectName);
		LewdBoundStatusEffect = X2Effect_LewdBoundStatus(BindEffectState.GetX2Effect());



		if( BindEffectState.ApplyEffectParameters.SourceStateObjectRef == UnitState.GetReference() ) // Is on the attacking unit
		{
			SexSourceAnimationVisualization(ActionMetadata, VisualizeGameState.GetContext(), true);
			
			TargetMetadata.VisualizeActor = History.GetVisualizer(BindEffectState.ApplyEffectParameters.AbilityInputContext.PrimaryTarget.ObjectID);
			TargetMetadata.StateObject_OldState = History.GetGameStateForObjectID(BindEffectState.ApplyEffectParameters.AbilityInputContext.PrimaryTarget.ObjectID);
			TargetMetadata.StateObject_NewState = TargetMetadata.StateObject_OldState;
			TargetMetadata.LastActionAdded = ActionMetadata.LastActionAdded;
			
			SexTargetAnimationVisualization(TargetMetadata, VisualizeGameState.GetContext());
			`redscreen("Sex_BuildAffectedVisualizationDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD",, 'LogName');
		}

	}
}


static simulated function Actor GetPartnerVisualizer(VisualizationActionMetadata ActionMetadata, XComGameStateContext_Ability AbilityContext)
{
	local XComGameState_Unit BindSourceUnit;
	local XComGameState_Effect BindEffectState;
	local Actor PartnerVisualizer;
	local XComGameStateHistory History;

	History = `XCOMHISTORY;

	if( AbilityContext != none )
	{
		PartnerVisualizer = History.GetGameStateForObjectID(AbilityContext.InputContext.PrimaryTarget.ObjectID).GetVisualizer();
	}
	else
	{
		// The StateChangeContext is not a XComGameStateContext_Ability, so we need to get the primary target's ID another way
		BindSourceUnit = XComGameState_Unit(ActionMetadata.StateObject_NewState);
		BindEffectState = BindSourceUnit.GetUnitAffectedByEffectState(class'X2Effect_LewdBoundStatus'.default.EffectName);

		PartnerVisualizer = History.GetGameStateForObjectID(BindEffectState.ApplyEffectParameters.AbilityInputContext.PrimaryTarget.ObjectID).GetVisualizer();
	}

	return PartnerVisualizer;
}





// For non-terror missions, Panic is kicked off on all civilians by squad concealment being broken.
static function X2DataTemplate CreatePostLewdPanicAbility()
{
	local X2AbilityTemplate                 Template;
	//local X2Condition_UnitProperty          Condition;
	local X2AbilityTrigger_EventListener	EventListener;
	local X2AbilityCost_ActionPoints        ActionPointCost;
	local X2Condition_BattleState			TerrorCondition;
	local X2AbilityToHitCalc_RollStat		StatContestTiers;


	`CREATE_X2ABILITY_TEMPLATE(Template, 'PostLewdPanic');

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.bFreeCost = true;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Template.CinescriptCameraType = "Panic";

	StatContestTiers = new class'X2AbilityToHitCalc_RollStat';
	StatContestTiers.StatToRoll = eStat_Will;
	StatContestTiers.BaseChance = 100;
	Template.AbilityToHitCalc = StatContestTiers;

	TerrorCondition = new class'X2Condition_BattleState';
	TerrorCondition.bCiviliansNotTargetedByAliens = true;
	Template.AbilityShooterConditions.AddItem(TerrorCondition);

	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilitySourceName = 'eAbilitySource_Standard';

	EventListener = new class'X2AbilityTrigger_EventListener';
	EventListener.ListenerData.Deferral = ELD_OnStateSubmitted;
	EventListener.ListenerData.EventID = 'UnitLewdBoundRemoved';
	EventListener.ListenerData.EventFn = class'XComGameState_Ability'.static.AbilityTriggerEventListener_Self;
	EventListener.ListenerData.Filter = eFilter_None;
	Template.AbilityTriggers.AddItem(EventListener);

	Template.AddShooterEffectExclusions();

	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.AddShooterEffect(class'X2StatusEffects'.static.CreateShatteredStatusEffect());
	//Template.AddShooterEffect(class'X2StatusEffects'.static.CreateBleedingStatusEffect(1,0));

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = TypicalAbility_BuildVisualization;
	Template.bSkipFireAction = true;

	return Template;
}


DefaultProperties
{
	//BindSustainedEffectName="LewdBindSustainedEffect"
	BindSustainedEffectName="BindSustainedEffect"  // Use the viper's sustainedeffectname, so that UnitHasActionsAvailable() returns falseope no bad byeffects...
	GetOverHereAbilityName="GetOverHere"
	SexAbilityName="Sex"
	EndSexAbilityName="EndSex"
	EndSexActionPoint="EndSexActionPoint"
	LewdBindActionPointType="LewdBindActionPointType"
	//LewdSourceAnimLoopName="Lewd_Loop"
	//LewdTargetAnimLoopName="Lewd_Loop"	
	
	//LewdSourceAnimLoopName="Lewd_Sectoid_1_Sectoid_Loop_1"
	//LewdTargetAnimLoopName="Lewd_Sectoid_1_Soldier_Loop_1"
	
	//LewdTargetsFemale=true	Moved to ini
	//LewdTargetsMale=true		Moved to ini
}


