// This is an Unreal Script

class X2Action_HideAttachments extends X2Action;



var private XComGameState_Unit	UnitState;

var bool bDoHide;


function Init()
{
	super.Init();
	//AbilityContext = XComGameStateContext_Ability(StateChangeContext);
	UnitState =  XComGameState_Unit(Metadata.StateObject_NewState);
}

static function AddHideAttachmentToTrack(out VisualizationActionMetadata ActionMetadata, XComGameStateContext Context, bool bInDoHide)
{
	local X2Action_HideAttachments HideAttachementsAction;
	
	HideAttachementsAction = X2Action_HideAttachments(class'X2Action_HideAttachments'.static.AddToVisualizationTree(ActionMetadata, Context, false, ActionMetadata.LastActionAdded));
	HideAttachementsAction.bDoHide = bInDoHide;
}


simulated state Executing
{	

Begin:

	UnitPawn.HideAllAttachments(bDoHide);
	CompleteAction();
}
