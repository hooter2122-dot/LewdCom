//-----------------------------------------------------------
// Used by the visualizer system to control a Visualization Actor
//-----------------------------------------------------------
class X2Action_PlayAnimationMultipleUnits extends X2Action;

//Cached info for the unit performing the action
//*************************************
var private CustomAnimParams	Params;
var private XGUnit				PartnerVisualizer;
var private XComUnitPawn		PartnerUnitPawn;

var private Vector				DesiredAnimLocation;
var private Vector				DesiredFaceDir;

var XComGameState_Unit	SourceUnit;
var XComGameState_Unit	TargetUnit;

var name AnimNameSource;
var name AnimNameTarget;

//*************************************

function Init()
{
	local XComGameStateHistory History;

	super.Init();
	History = `XCOMHISTORY;
	
	
	PartnerVisualizer = XGUnit(TargetUnit.GetVisualizer());
	PartnerUnitPawn = PartnerVisualizer.GetPawn();

	DesiredAnimLocation = VLerp(UnitPawn.Location, PartnerVisualizer.Location, 0.5f);
	DesiredAnimLocation.Z = Unit.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor
}

function ForceImmediateTimeout()
{
	// Do nothing. This is causing the animation to not finish. This animation has a fixup that
	// gets the two units to their desired positions.
}


function bool CheckInterrupted()
{
	return VisualizationBlockContext.InterruptionStatus == eInterruptionStatus_Interrupt;
}


simulated state Executing
{	

	function PlayLoopAnim(XComUnitPawn PlayOnPawn, bool bIsAttacker)
	{
		local XComGameState_Effect LewdBoundStatus;
		local vector FinalDesiredAnimLocation;

		Params = default.Params;

		// I don't get the animation impl, but each need their own Z.
		FinalDesiredAnimLocation = DesiredAnimLocation;
		FinalDesiredAnimLocation.Z = PlayOnPawn.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor
		// //FinalDesiredAnimLocation.Z = Unit.GetDesiredZForLocation(DesiredAnimLocation); // Keep their Z on the floor
		
		Params.DesiredEndingAtoms.Add(1);
		Params.DesiredEndingAtoms[0].Translation = PlayOnPawn.Location;		
		Params.DesiredEndingAtoms[0].Rotation = QuatFromRotator(PlayOnPawn.Rotation);
		Params.DesiredEndingAtoms[0].Scale = 1.0f;
		Params.BlendTime = 0.1;
		

		LewdBoundStatus = SourceUnit.GetUnitAffectedByEffectState(class'X2Effect_LewdBoundStatus'.default.EffectName);

		if(bIsAttacker)
		{
			Params.AnimName = AnimNameSource;
		} 
		else
		{
			Params.AnimName = AnimNameTarget;
		}
		
		Params.Looping = true;


		PlayOnPawn.GetAnimTreeController().SetAllowNewAnimations(true);
		PlayOnPawn.GetAnimTreeController().PlayFullBodyDynamicAnim(Params);
	}


Begin:

	//Make the target face us
	Sleep(0.1f);
	//Wait for the idle state machine to return to idle, which means they are facing each other
	//while( UnitPawn.m_kGameUnit.IdleStateMachine.IsEvaluatingStance() || PartnerUnitPawn.m_kGameUnit.IdleStateMachine.IsEvaluatingStance() || bInterrupted)
	//{
	//	Sleep(0.01f);
	//}
	

	// Might need for cleaner transition, test later
	Unit.IdleStateMachine.PersistentEffectIdleName = '';
	PlayLoopAnim(UnitPawn, true);

	PartnerVisualizer.IdleStateMachine.PersistentEffectIdleName = '';
	PlayLoopAnim(PartnerUnitPawn, false); 

	CompleteAction();
}

event bool BlocksAbilityActivation()
{
	return true;
}