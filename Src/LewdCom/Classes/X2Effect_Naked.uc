// This is an Unreal Script

class X2Effect_Naked extends X2Effect_Persistent;


var name NakedName;
var /*localized*/ string NakedFriendlyName;
var /*localized*/ string NakedFriendlyDesc;
var /*localized*/ string NakedEffectAcquiredString;
var /*localized*/ string NakedEffectTickedString;
var /*localized*/ string NakedEffectLostString;


static function X2Effect_Naked CreateNakedEffect(int NumTurns, bool bIsInfinite)
{
	local X2Effect_Naked Effect;

	
	Effect = new class'X2Effect_Naked';
	Effect.EffectName = default.NakedName;
	Effect.BuildPersistentEffect(NumTurns ,, false,,eGameRule_PlayerTurnBegin);
	Effect.SetDisplayInfo(ePerkBuff_Penalty, default.NakedFriendlyName, default.NakedFriendlyDesc, "img:///UILibrary_PerkIcons.UIPerk_burn");
	Effect.bRemoveWhenTargetDies = true;
	Effect.DuplicateResponse = eDupe_Refresh;
	Effect.bCanTickEveryAction = true;

	return Effect;
}


simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComGameState_Unit SourceUnit;
	//local XComUnitPawn SourceUnitPawn;

	super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);
	
	SourceUnit = XComGameState_Unit(NewGameState.GetGameStateForObjectID(ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	//SourceUnitPawn = XGUnit(SourceUnit.GetVisualizer()).GetPawn();
	
	class'LewdLib'.static.SetClothesRemoved(true,  SourceUnit);
	class'LewdLib'.static.SetWeaponsHidden(true,  SourceUnit);

	`redscreen("X2Effect_Naked::OnEffectAdded",, 'LogName');
}


simulated function OnEffectRemoved(const out EffectAppliedData ApplyEffectParameters, XComGameState NewGameState, bool bCleansed, XComGameState_Effect RemovedEffectState)
{
	local XComGameState_Unit SourceUnit;
	//local XComUnitPawn SourceUnitPawn;

	super.OnEffectRemoved(ApplyEffectParameters, NewGameState, bCleansed, RemovedEffectState);

	SourceUnit = XComGameState_Unit(NewGameState.GetGameStateForObjectID(ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	//SourceUnitPawn = XGUnit(SourceUnit.GetVisualizer()).GetPawn();
	
	class'LewdLib'.static.SetClothesRemoved(false,  SourceUnit);
	class'LewdLib'.static.SetWeaponsHidden(false,  SourceUnit);

	`redscreen("X2Effect_Naked::OnEffectRemoved",, 'LogName');
}


defaultproperties
{
	NakedName = 'Naked';
	NakedFriendlyName = "Naked";
	NakedFriendlyDesc = "Is Naked";
	//DuplicateResponse = eDupe_Refresh;
	//bInfiniteDuration = false;
	//bCanTickEveryAction=true
}