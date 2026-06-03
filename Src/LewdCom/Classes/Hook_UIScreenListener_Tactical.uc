class Hook_UIScreenListener_Tactical extends UIScreenListener;

event OnInit(UIScreen Screen)
{
	if (Screen == none)
		return;

	Screen.SetTimer(2.0, false, 'XSWeightTacticalPass', self);
	Screen.SetTimer(5.0, true, 'XSWeightTacticalPass', self);
}

simulated function XSWeightTacticalPass()
{
	class'X2DownloadableContentInfo_LewdCom'.static.ApplyWeightsToLostAndAdventInHistory();
}

defaultproperties
{
	ScreenClass=class'UITacticalHUD'
}
