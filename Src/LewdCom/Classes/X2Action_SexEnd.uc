//-----------------------------------------------------------
// Used by the visualizer system to control a Visualization Actor
//-----------------------------------------------------------
class X2Action_SexEnd extends X2Action;

var StateObjectReference                    PartnerUnitRef;

//Cached info for performing the action
//*************************************
var private CustomAnimParams				Params;
var private XComGameState_Unit				UnitState, PartnerUnitState;
var private Vector							DesiredLocation;
var private XGUnit				            PartnerVisualizer;
var private XComUnitPawn		            PartnerUnitPawn;
var private bool                            bUnitIsAliveAndConcious, bPartnerIsAliveAndConcious;
var private AnimNodeSequence	            UnitAnimSeq, PartnerAnimSeq;
//*************************************

function Init()
{
	local XComGameStateHistory History;

	super.Init();

	History = `XCOMHISTORY;

	UnitState = Unit.GetVisualizedGameState(CurrentHistoryIndex);

	`assert(PartnerUnitRef.ObjectID != 0);

	PartnerVisualizer = XGUnit(History.GetVisualizer(PartnerUnitRef.ObjectID));
	PartnerUnitPawn = PartnerVisualizer.GetPawn();
	PartnerUnitState = PartnerVisualizer.GetVisualizedGameState(CurrentHistoryIndex);

	bUnitIsAliveAndConcious = UnitState.IsAlive() && !UnitState.IsUnconscious() && !UnitState.IsBleedingOut();
	bPartnerIsAliveAndConcious = PartnerUnitState.IsAlive() && !PartnerUnitState.IsUnconscious() && !PartnerUnitState.IsBleedingOut();
}

simulated state Executing
{
	function AnimNodeSequence EndBind(XComGameState_Unit PlayOnGameStateUnit, XGUnit PlayOnUnit, XComUnitPawn PlayOnPawn, name AnimName)
	{
		PlayOnPawn.EnableRMA(true,true);
		PlayOnPawn.EnableRMAInteractPhysics(true);

		Params = default.Params;
		Params.AnimName = AnimName;//'NO_BindStop'; // Currently just have them teleport back to tile
		DesiredLocation = `XWORLD.GetPositionFromTileCoordinates(PlayOnGameStateUnit.TileLocation);
	
		// Set Z so our feet are on the ground
		DesiredLocation.Z = PlayOnUnit.GetDesiredZForLocation(DesiredLocation);
		Params.DesiredEndingAtoms.Add(1);
		Params.DesiredEndingAtoms[0].Translation = DesiredLocation;
		Params.DesiredEndingAtoms[0].Rotation = QuatFromRotator(PlayOnPawn.Rotation);
		Params.DesiredEndingAtoms[0].Scale = 1.0f;

		class'LewdLib'.static.LogActivity("SexEnd EndBind for unit " $ string(PlayOnGameStateUnit.GetMyTemplateName()));

		PlayOnUnit.IdleStateMachine.PersistentEffectIdleName = '';
		PlayOnPawn.GetAnimTreeController().SetAllowNewAnimations(true);
		return PlayOnPawn.GetAnimTreeController().PlayFullBodyDynamicAnim(Params);
	}

Begin:

	//UnitPawn.EnableRMA(true,true);
	//UnitPawn.EnableRMAInteractPhysics(true);
	
	if( bUnitIsAliveAndConcious )
	{
		UnitAnimSeq = EndBind(UnitState, Unit, UnitPawn, 'NOANIM');
	}

	if( bPartnerIsAliveAndConcious )
	{
		class'LewdLib'.static.LogActivity("SexEnd partner alive/conscious.");
		PartnerAnimSeq = EndBind(PartnerUnitState, PartnerVisualizer, PartnerUnitPawn, 'NOANIM');
		PartnerUnitPawn.GetAnimTreeController().SetGenderBlenderBlendTarget(1.0f,0.0f);
	}

	FinishAnim(UnitAnimSeq);
	FinishAnim(PartnerAnimSeq);
	
	// Restore outfits on both participants.
	class'LewdLib'.static.LogActivity("SexEnd completed.");
	class'LewdLib'.static.SetClothesRemoved(true, UnitState);
	class'LewdLib'.static.SetClothesRemoved(true, PartnerUnitState);
	class'LewdLib'.static.SetWeaponsHidden(false, UnitState);
	class'LewdLib'.static.SetWeaponsHidden(false, PartnerUnitState);
	//PartnerUnitPawn.HideAllAttachments(false);

	// Enable Anim Weight (Dong physics)
	class'LewdLib'.static.SetFullAnimWeightEnabled(UnitPawn, true);

	UnitPawn.bSkipIK = false;
	PartnerUnitPawn.bSkipIK = false;

	CompleteAction();
}

event bool BlocksAbilityActivation()
{
	return true;
}