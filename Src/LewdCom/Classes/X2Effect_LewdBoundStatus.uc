// This is added to both the attacker and bound one

class X2Effect_LewdBoundStatus extends X2Effect_PersistentStatChange config(LewComSettings);

var bool bIsOnUnitBeingBound;
var config int SexHealAmount;

static function X2Effect_LewdBoundStatus CreateSexBoundStatusEffect(int NumTurns, bool bIsInfinite, bool bOnUnitBeingBound)
{
	local X2Effect_LewdBoundStatus     PersistentStatChangeEffect;

	PersistentStatChangeEffect = new class'X2Effect_LewdBoundStatus';
	PersistentStatChangeEffect.EffectName = class'X2Effect_LewdBoundStatus'.default.EffectName;
	PersistentStatChangeEffect.DuplicateResponse = eDupe_Refresh;
	PersistentStatChangeEffect.BuildPersistentEffect(NumTurns, bIsInfinite, true,,eGameRule_PlayerTurnBegin);

	PersistentStatChangeEffect.bIsOnUnitBeingBound = bOnUnitBeingBound;
	PersistentStatChangeEffect.AddPersistentStatChange(eStat_ArmorMitigation, 4);
	if( bOnUnitBeingBound )
	{
		PersistentStatChangeEffect.SetDisplayInfo(ePerkBuff_Penalty, class'X2StatusEffects'.default.BoundFriendlyName, class'X2StatusEffects'.default.BoundFriendlyDesc, "img:///UILibrary_PerkIcons.UIPerk_viper_bind");
	}
	PersistentStatChangeEffect.AddPersistentStatChange(eStat_Mobility, class'X2StatusEffects'.default.BOUND_MOBILITY_ADJUST, MODOP_PostMultiplication);
	
	PersistentStatChangeEffect.EffectHierarchyValue = 900;//default.BIND_HIERARCHY_VALUE;
	PersistentStatChangeEffect.bRemoveWhenTargetDies = true;
	PersistentStatChangeEffect.bCanTickEveryAction = true;

	// PersistentStatChangeEffect.bTickWhenApplied = true; // Only affects array<X2Effect> ApplyOnTick effects;  

	return PersistentStatChangeEffect;
}



simulated protected function OnEffectAdded(
    const out EffectAppliedData ApplyEffectParameters,
    XComGameState_BaseObject kNewTargetState,
    XComGameState NewGameState,
    XComGameState_Effect NewEffectState)
{
    local XComGameState_Unit SourceUnit, TargetUnit;
    local X2Effect_LewdBoundStatus Effect;
	local int HealAmount;

    super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);

    SourceUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', ApplyEffectParameters.SourceStateObjectRef.ObjectID));
    TargetUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', ApplyEffectParameters.TargetStateObjectRef.ObjectID));

    if (SourceUnit == none || TargetUnit == none)
        return;

    // --- EXISTING LOGIC ---
    TargetUnit.SetUnitFloatValue(
        class'X2Ability_DefaultAbilitySet'.default.ImmobilizedValueName,
        1,
        eCleanup_BeginTactical
    );

    `XEVENTMGR.TriggerEvent('UnitLewdBound', TargetUnit, SourceUnit, NewGameState);

    Effect = X2Effect_LewdBoundStatus(NewEffectState.GetX2Effect());
	if (Effect != none && Effect.bIsOnUnitBeingBound)
	{
		HealAmount = default.SexHealAmount;
		if (SourceUnit.IsAlive())
		{
			SourceUnit.SetCurrentStat(
				eStat_HP,
				Min(SourceUnit.GetCurrentStat(eStat_HP) + HealAmount, SourceUnit.GetMaxStat(eStat_HP))
			);
		}

		if (TargetUnit.IsAlive() && TargetUnit.ObjectID != SourceUnit.ObjectID)
		{
			TargetUnit.SetCurrentStat(
				eStat_HP,
				Min(TargetUnit.GetCurrentStat(eStat_HP) + HealAmount, TargetUnit.GetMaxStat(eStat_HP))
			);
		}
	}
}


simulated function OnEffectRemoved(const out EffectAppliedData ApplyEffectParameters, XComGameState NewGameState, bool bCleansed, XComGameState_Effect RemovedEffectState)
{
	local XComGameState_Unit TargetUnit, SourceUnit;
	local X2Effect_LewdBoundStatus Effect;
	local int HealAmount;
	
	super.OnEffectRemoved(ApplyEffectParameters, NewGameState, bCleansed, RemovedEffectState);

	SourceUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	TargetUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', ApplyEffectParameters.TargetStateObjectRef.ObjectID));

	if (TargetUnit != none)
		TargetUnit.SetUnitFloatValue(class'X2Ability_DefaultAbilitySet'.default.ImmobilizedValueName, 0);

	Effect = X2Effect_LewdBoundStatus(RemovedEffectState.GetX2Effect());
	if (Effect == none || !Effect.bIsOnUnitBeingBound)
		return;

	HealAmount = default.SexHealAmount;
	if (SourceUnit != none && SourceUnit.IsAlive())
	{
		SourceUnit.SetCurrentStat(
			eStat_HP,
			Min(SourceUnit.GetCurrentStat(eStat_HP) + HealAmount, SourceUnit.GetMaxStat(eStat_HP))
		);
	}
	if (TargetUnit != none && TargetUnit.IsAlive() && (SourceUnit == none || TargetUnit.ObjectID != SourceUnit.ObjectID))
	{
		TargetUnit.SetCurrentStat(
			eStat_HP,
			Min(TargetUnit.GetCurrentStat(eStat_HP) + HealAmount, TargetUnit.GetMaxStat(eStat_HP))
		);
	}

	if (bCleansed)
	{
		`XEVENTMGR.TriggerEvent('LewdInterrupted', TargetUnit, RemovedEffectState, NewGameState);
	}
	else
	{
		class'X2Ability_LewdComGeneral'.static.ApplyPostLewdUnconscious(TargetUnit, ApplyEffectParameters, NewGameState);
		// EventData must be the bind victim for AbilityTriggerEventListener_Self (backup if listener works).
		`XEVENTMGR.TriggerEvent('LewdCompleted', TargetUnit, RemovedEffectState, NewGameState);
	}
}


//}
//
//
function LEWDAnimInfo GetAnimInfo(XComGameState_Unit SourceUnit, int AnimIndex)
{
	return class'LewdLib'.static.GetLewdAnimInfoForUnit(SourceUnit, AnimIndex);
}

function name GetLewdAnimLoopNameForUnit(XComGameState_Unit SourceUnit, bool bIsForBound, int LoopIndex)
{
	return class'LewdLib'.static.GetLewdAnimLoopNameForUnit(SourceUnit, !bIsForBound, 0, LoopIndex );
}

//function name GetAnimName(X2Effect_LewdBoundStatus Effect)
//{
	//local LEWDAnimInfo AnimInfo;
		//// Pick last index if no more loop anims available, assumes SourceLoopAnims and TargetLoopAnims are the same length
	//LoopIndex = EffectState.FullTurnsTicked < AnimInfo.SourceLoopAnims.Length ? EffectState.FullTurnsTicked : AnimInfo.SourceLoopAnims.Length - 1;
//
	//AnimInfo = GetAnimInfo(SourceUnit, 0);
	//return Effect.bIsOnUnitBeingBound ? AnimInfo.TargetLoopAnims[LoopIndex] : AnimInfo.SourceLoopAnims[LoopIndex];
//}

// Called from Sex_BuildVisualization
simulated function AddX2ActionsForVisualization(XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata, name EffectApplyResult)
{
	local X2Action_PersistentEffect PersistentEffectAction;
	local XComGameState_Effect EffectState;
	local X2Effect_LewdBoundStatus Effect;
	local XComGameStateHistory History;
	local XComGameState_Unit SourceUnit, TargetUnit, SelfUnit;
	local VisualizationActionMetadata TargetMetadata;

	super.AddX2ActionsForVisualization( VisualizeGameState,  ActionMetadata,  EffectApplyResult);

	History = `XCOMHISTORY;

	if( EffectApplyResult != 'AA_Success' )
	{
		return;
	}

	if (XComGameState_Unit(ActionMetadata.StateObject_NewState) == none)
		return;

	foreach VisualizeGameState.IterateByClassType(class'XComGameState_Effect', EffectState)
	{
		if (EffectState.GetX2Effect() == self) { break; }
	}

	Effect = X2Effect_LewdBoundStatus(EffectState.GetX2Effect()); // This is the "template"
	SourceUnit = XComGameState_Unit(History.GetGameStateForObjectID(EffectState.ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(EffectState.ApplyEffectParameters.TargetStateObjectRef.ObjectID));
	
	// Anim change
	// Only runs on tthe bound one, where source is the attacker and target is self, makes sure that the animations are synced
	// Maybe make each do their own thing but search for the other's action in the viztree... hmm.
	if(Effect.bIsOnUnitBeingBound) 
	{

		//class'X2Action_SexBegin'.static.AddToVisualizationTree(ActionMetadata, VisualizeGameState.GetContext(), false, ActionMetadata.LastActionAdded);

		//for the source
		PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(ActionMetadata, VisualizeGameState.GetContext(), false, ActionMetadata.LastActionAdded));
		PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(SourceUnit, false, 0);

		////for the target
		TargetMetadata.VisualizeActor = TargetUnit.GetVisualizer();
		TargetMetadata.StateObject_OldState = TargetUnit;
		TargetMetadata.StateObject_NewState = TargetUnit;
		TargetMetadata.LastActionAdded = ActionMetadata.LastActionAdded;
		
		PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(TargetMetadata, VisualizeGameState.GetContext(), false, TargetMetadata.LastActionAdded));
		PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(SourceUnit, true, 0);
	}

	
	// End Anim change

	if(Effect.bIsOnUnitBeingBound) 
	{
		class'X2StatusEffects'.static.AddEffectSoundAndFlyOverToTrack(ActionMetadata, VisualizeGameState.GetContext(), "Sex", '', eColor_Bad, class'UIUtilities_Image'.const.UnitStatus_Bound);
		class'X2StatusEffects'.static.AddEffectMessageToTrack(
			ActionMetadata,
			"<XGParam:StrValue0/!UnitName/> is getting fucked.",
			VisualizeGameState.GetContext(),
			"Sex",
			"img:///UILibrary_PerkIcons.UIPerk_viper_bind",
			eUIState_Bad);
		class'X2StatusEffects'.static.UpdateUnitFlag(ActionMetadata, VisualizeGameState.GetContext());
	}
}




simulated function AddX2ActionsForVisualization_Tick(XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata, const int TickIndex, XComGameState_Effect EffectState)
{
	local XComGameState_Unit UnitState;
	local X2Effect_LewdBoundStatus Effect;
	local X2Action_PersistentEffect PersistentEffectAction;
	local XComGameState_Unit SourceUnit, TargetUnit, SelfUnit;
	local XComGameStateHistory History;
	//local LEWDAnimInfo AnimInfo;
	local VisualizationActionMetadata TargetMetadata;
	local X2Action_PlayAnimationMultipleUnits PlayAnimationAction;

	super.AddX2ActionsForVisualization_Tick(VisualizeGameState,ActionMetadata,TickIndex,EffectState);

	History = `XCOMHISTORY;


	UnitState = XComGameState_Unit(ActionMetadata.StateObject_NewState);
	if (UnitState == none)
		return;


	Effect = X2Effect_LewdBoundStatus(EffectState.GetX2Effect()); // This is the "template"
	SourceUnit = XComGameState_Unit(History.GetGameStateForObjectID(EffectState.ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(EffectState.ApplyEffectParameters.TargetStateObjectRef.ObjectID));
	SelfUnit = Effect.bIsOnUnitBeingBound ? TargetUnit : SourceUnit;



	
	// Anim change
	// Only runs on tthe bound one, where source is the attacker and target is self, makes sure that the animations are synced
	// Maybe make each do their own thing but search for the other's action in the viztree... hmm.
	if(Effect.bIsOnUnitBeingBound) 
	{
		// Anim change
		//AnimInfo = GetAnimInfo(SourceUnit, 0);

	

		////for the source(attacker)
		TargetMetadata.VisualizeActor = SourceUnit.GetVisualizer();
		TargetMetadata.StateObject_OldState = SourceUnit;
		TargetMetadata.StateObject_NewState = SourceUnit;
		TargetMetadata.LastActionAdded = ActionMetadata.LastActionAdded;
		
		PlayAnimationAction = X2Action_PlayAnimationMultipleUnits(class'X2Action_PlayAnimationMultipleUnits'.static.AddToVisualizationTree(TargetMetadata, VisualizeGameState.GetContext(), false, TargetMetadata.LastActionAdded));
		PlayAnimationAction.SourceUnit = SourceUnit;
		PlayAnimationAction.TargetUnit = TargetUnit;
		PlayAnimationAction.AnimNameSource = GetLewdAnimLoopNameForUnit(SourceUnit, false,  EffectState.FullTurnsTicked);
		PlayAnimationAction.AnimNameTarget = GetLewdAnimLoopNameForUnit(SourceUnit, true,  EffectState.FullTurnsTicked);
		
		PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(TargetMetadata, VisualizeGameState.GetContext(), false, TargetMetadata.LastActionAdded));
		PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(SourceUnit, false,  EffectState.FullTurnsTicked);

		//for the target(self)
		PersistentEffectAction = X2Action_PersistentEffect(class'X2Action_PersistentEffect'.static.AddToVisualizationTree(ActionMetadata, VisualizeGameState.GetContext(), false, ActionMetadata.LastActionAdded));
		PersistentEffectAction.IdleAnimName = GetLewdAnimLoopNameForUnit(SourceUnit, true,  EffectState.FullTurnsTicked);
	}
	
	// End Anim change

	if(Effect.bIsOnUnitBeingBound) 
	{
		class'X2StatusEffects'.static.AddEffectCameraPanToAffectedUnitToTrack(ActionMetadata, VisualizeGameState.GetContext());
		class'X2StatusEffects'.static.AddEffectSoundAndFlyOverToTrack(ActionMetadata, VisualizeGameState.GetContext(), "Sex", '', eColor_Bad, class'UIUtilities_Image'.const.UnitStatus_Bound);
		 class'X2StatusEffects'.static.AddEffectMessageToTrack(
	 		ActionMetadata,
	 		 "<XGParam:StrValue0/!UnitName/> is still fucking.",
	 		VisualizeGameState.GetContext(),
	 		"Sex",
	 		"img:///UILibrary_PerkIcons.UIPerk_viper_bind",
	 		eUIState_Warning);
		 class'X2StatusEffects'.static.UpdateUnitFlag(ActionMetadata, VisualizeGameState.GetContext());
	}
}

simulated function AddX2ActionsForVisualization_Removed(XComGameState VisualizeGameState, out VisualizationActionMetadata ActionMetadata, const name EffectApplyResult, XComGameState_Effect RemovedEffect)
{
	local XComGameState_Unit UnitState;

	super.AddX2ActionsForVisualization_Removed( VisualizeGameState,   ActionMetadata,  EffectApplyResult, RemovedEffect);

	UnitState = XComGameState_Unit(ActionMetadata.StateObject_NewState);
	if (UnitState == none)
		return;

	// dead units should not be reported
	if( !UnitState.IsAlive() ) { return; }

	`LOG("ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ");

	class'X2StatusEffects'.static.AddEffectMessageToTrack(
		ActionMetadata,
		"<XGParam:StrValue0/!UnitName/> is no longer fucking.",
		VisualizeGameState.GetContext(),
		"Sex",
		"img:///UILibrary_PerkIcons.UIPerk_viper_bind",
		eUIState_Good);
	class'X2StatusEffects'.static.UpdateUnitFlag(ActionMetadata, VisualizeGameState.GetContext());
}

DefaultProperties
{
	bRemoveWhenSourceDies=true
	bRemoveWhenTargetDies=true
	DuplicateResponse=eDupe_Ignore
	EffectName="LewdBoundStatus"
	bIsImpairingMomentarily=true //Standard mechanism to send an impairing event when added. 
	SexHealAmount=10
}