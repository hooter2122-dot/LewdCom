//-----------------------------------------------------------
// Used by the visualizer system to control a Visualization Actor
//-----------------------------------------------------------
class X2Action_SexBegin extends X2Action;

//Cached info for the unit performing the action
//*************************************
var private CustomAnimParams	Params;
var private Actor				PartnerVisualizer;
var private XComUnitPawn		PartnerUnitPawn;
var private XComGameStateContext_Ability AbilityContext;

var private Vector				DesiredAnimLocation;
var private Vector				DesiredFaceDir;
var private AnimNodeSequence	ShooterAnim;
var private AnimNodeSequence	TargetAnim;
var private XComGameState       VisualizeGameState;

var private XComGameState_Unit	SourceUnit;
var private XComGameState_Unit	TargetUnit;

//*************************************

function Init()
{
	local XComGameStateHistory History;
	local XComGameState_Effect BindEffectState;
	//local XComGameState_Unit BindSourceUnit;

	super.Init();
	
	AbilityContext = XComGameStateContext_Ability(StateChangeContext);
	

	History = `XCOMHISTORY;

	SourceUnit =  XComGameState_Unit(Metadata.StateObject_NewState);
	
	if( AbilityContext != none )
	{
		TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(AbilityContext.InputContext.PrimaryTarget.ObjectID));
		PartnerVisualizer = TargetUnit.GetVisualizer();
		VisualizeGameState = AbilityContext.GetLastStateInInterruptChain();
	}
	else
	{	// Sync function ends up here

		// The StateChangeContext is not a XComGameStateContext_Ability, so we need to get the primary target's ID another way
		//BindSourceUnit = XComGameState_Unit(Metadata.StateObject_NewState);
		BindEffectState = SourceUnit.GetUnitAffectedByEffectState(class'X2Effect_LewdBoundStatus'.default.EffectName);
		TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(BindEffectState.ApplyEffectParameters.AbilityInputContext.PrimaryTarget.ObjectID));
		PartnerVisualizer = TargetUnit.GetVisualizer();
	}


	PartnerUnitPawn = XGUnit(PartnerVisualizer).GetPawn();

	DesiredAnimLocation = VLerp(UnitPawn.Location, PartnerVisualizer.Location, 0.5f);
	DesiredAnimLocation.Z = Unit.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor
}

function ForceImmediateTimeout()
{
	// Do nothing. This is causing the animation to not finish. This animation has a fixup that
	// gets the two units to their desired positions.
}

function NotifyTargetsAbilityApplied()
{
	local XComGameState_EnvironmentDamage EnvironmentDamageEvent;

	if( VisualizeGameState != none )
	{
		foreach VisualizeGameState.IterateByClassType(class'XComGameState_EnvironmentDamage', EnvironmentDamageEvent)
		{
			`XEVENTMGR.TriggerEvent('Visualizer_WorldDamage', EnvironmentDamageEvent, self);
		}
	}
}

function bool CheckInterrupted()
{
	return VisualizationBlockContext.InterruptionStatus == eInterruptionStatus_Interrupt;
}

function LEWDAnimInfo GetAnimInfo(int AnimIndex)
{
	return class'LewdLib'.static.GetLewdAnimInfoForUnit(SourceUnit, AnimIndex);
}


simulated state Executing
{	
	function AnimNodeSequence PlayBindAnim(XComUnitPawn PlayOnPawn, vector FaceDir, bool bIsAttacker)
	{
		local vector UpdatedFaceDir;
		local vector FinalDesiredAnimLocation;
		local LEWDAnimInfo AnimInfo;

		UpdatedFaceDir = FaceDir;
		UpdatedFaceDir.Z = 0;

		Params = default.Params;
		AnimInfo = GetAnimInfo(0);

		if(bIsAttacker)
		{
			Params.AnimName = AnimInfo.SourceBeginAnim != '' ? AnimInfo.SourceBeginAnim : AnimInfo.SourceLoopAnims[0].LoopAnim; 
		} 
		else
		{
			Params.AnimName = AnimInfo.TargetBeginAnim != '' ? AnimInfo.TargetBeginAnim : AnimInfo.TargetLoopAnims[0].LoopAnim; 
		}


		Params.DesiredEndingAtoms.Add(1);

		// I don't get the animation impl, but each need their own Z.
		FinalDesiredAnimLocation = DesiredAnimLocation;
		FinalDesiredAnimLocation.Z = PlayOnPawn.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor
		//FinalDesiredAnimLocation.Z = Unit.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor

		Params.DesiredEndingAtoms[0].Translation = FinalDesiredAnimLocation;		
		Params.DesiredEndingAtoms[0].Rotation = QuatFromRotator(Rotator(UpdatedFaceDir));
		Params.DesiredEndingAtoms[0].Scale = 1.0f;
		Params.BlendTime = 0.01;
		
		// TEMP, if use transition in LATER, remove this line cause this line just teleport the actors( the above atom thing is smoother)
		PlayOnPawn.SetLocationNoCollisionCheck(FinalDesiredAnimLocation);
		PlayOnPawn.SetRotation(Rotator(UpdatedFaceDir));

		// Remove the male/female automatic thing, cause I don't know the details
		//PlayOnPawn.GetAnimTreeController().SetGenderBlenderBlendTarget(0.0f,0.0f);
		//PlayOnPawn.UpdateAnimations();

		return PlayOnPawn.GetAnimTreeController().PlayFullBodyDynamicAnim(Params);
	}

	function PlayBindLoopAnim(XComUnitPawn PlayOnPawn, bool bIsAttacker)
	{
		local LEWDAnimInfo AnimInfo;

		Params = default.Params;
		
		AnimInfo = GetAnimInfo(0);



		if(bIsAttacker)
		{
			Params.AnimName = AnimInfo.SourceLoopAnims[0].LoopAnim;
		} 
		else
		{
			Params.AnimName = AnimInfo.TargetLoopAnims[0].LoopAnim;
		}

		//Params.AnimName = 'Lewd_Loop'; // This is the looping animation, but it is later taken over by x2effect_lewdboundstatus
		Params.Looping = true;
		PlayOnPawn.GetAnimTreeController().PlayFullBodyDynamicAnim(Params);
	}

	function StartFacingEachOther()
	{
		local Vector FaceVector;
		
		FaceVector = UnitPawn.Location - PartnerUnitPawn.Location;
		FaceVector = Normal(FaceVector);

		UnitPawn.m_kGameUnit.IdleStateMachine.ForceHeading(-FaceVector);
		PartnerUnitPawn.m_kGameUnit.IdleStateMachine.ForceHeading(FaceVector);
	}

Begin:

	//Make the target face us
	StartFacingEachOther();
	Sleep(0.1f);
	//Wait for the idle state machine to return to idle, which means they are facing each other
	while( UnitPawn.m_kGameUnit.IdleStateMachine.IsEvaluatingStance() || PartnerUnitPawn.m_kGameUnit.IdleStateMachine.IsEvaluatingStance() || bInterrupted)
	{
		Sleep(0.01f);
	}

	// Strip both participants (attacker + victim); previously only the target was stripped.
	class'LewdLib'.static.SetClothesRemoved(true, SourceUnit);
	class'LewdLib'.static.SetClothesRemoved(true, TargetUnit);
	class'LewdLib'.static.SetWeaponsHidden(true, SourceUnit);
	class'LewdLib'.static.SetWeaponsHidden(true, TargetUnit);

	// Disable Anim Weight (Dong physics)
	class'LewdLib'.static.SetFullAnimWeightEnabled(UnitPawn, false);
	
	DesiredFaceDir = PartnerUnitPawn.Location - UnitPawn.Location;

	UnitPawn.SetUpdateSkelWhenNotRendered(true);
	UnitPawn.EnableRMA(true, true);
	UnitPawn.EnableRMAInteractPhysics(true);
	ShooterAnim = PlayBindAnim(UnitPawn, DesiredFaceDir, true);

	PartnerUnitPawn.SetUpdateSkelWhenNotRendered(true);
	PartnerUnitPawn.EnableRMA(true, true);
	PartnerUnitPawn.EnableRMAInteractPhysics(true);
	TargetAnim = PlayBindAnim(PartnerUnitPawn, -DesiredFaceDir, false);

	UnitPawn.bSkipIK = false;
	PartnerUnitPawn.bSkipIK = false;

	NotifyTargetsAbilityApplied();

	//Make sure the animations are finished
	FinishAnim(ShooterAnim);
	FinishAnim(TargetAnim);
	

	// TEMP, if use transition in LATER, remove this line cause this line just teleport the actors( the above atom thing is smoother)
	//UnitPawn.SetLocationNoCollisionCheck(DesiredAnimLocation);
	//UnitPawn.SetRotation(Rotator(DesiredFaceDir));
	//PartnerUnitPawn.SetLocationNoCollisionCheck(DesiredAnimLocation);
	//PartnerUnitPawn.SetRotation(Rotator(-DesiredFaceDir));

	class'LewdLib'.static.LogActivity("SexBegin started for source=" $ string(SourceUnit.GetMyTemplateName()) $ ", target=" $ string(TargetUnit.GetMyTemplateName()));

	// Re-apply after bind anims; RMA/anim setup can refresh equipped armor meshes on ADVENT pawns.
	class'LewdLib'.static.SetClothesRemoved(true, SourceUnit);
	class'LewdLib'.static.SetClothesRemoved(true, TargetUnit);
	
	// Might need for cleaner transition, test later
	PlayBindLoopAnim(UnitPawn, true);
	PlayBindLoopAnim(PartnerUnitPawn, false); 

	//PartnerUnitPawn.HideAllAttachments(true);
	
	CompleteAction();
}

event bool BlocksAbilityActivation()
{
	return true;
}