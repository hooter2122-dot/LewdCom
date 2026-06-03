class X2Effect_LewdBindSustained extends X2Effect_Sustained;

simulated protected function OnEffectAdded(
    const out EffectAppliedData ApplyEffectParameters,
    XComGameState_BaseObject kNewTargetState,
    XComGameState NewGameState,
    XComGameState_Effect NewEffectState)
{
    local int Roll;

    super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);

    Roll = `SYNC_RAND(4);
    NewEffectState.iTurnsRemaining = Roll + 2;
}

simulated function OnEffectRemoved(
    const out EffectAppliedData ApplyEffectParameters,
    XComGameState NewGameState,
    bool bCleansed,
    XComGameState_Effect RemovedEffectState
)
{
    local XComGameState_Unit SourceState, TargetState;

    super.OnEffectRemoved(ApplyEffectParameters, NewGameState, bCleansed, RemovedEffectState);

    SourceState = XComGameState_Unit(
        NewGameState.ModifyStateObject(class'XComGameState_Unit',
        ApplyEffectParameters.SourceStateObjectRef.ObjectID)
    );

    TargetState = XComGameState_Unit(
        NewGameState.ModifyStateObject(class'XComGameState_Unit',
        ApplyEffectParameters.TargetStateObjectRef.ObjectID)
    );
}



defaultproperties
{
}