class Hook_UIScreenListener_Strategy extends UIScreenListener;

event OnInit(UIScreen Screen)
{
	if (Screen == none)
	{
		return;
	}

	if (UIStrategyMap(Screen) != none)
	{
		Screen.SetTimer(2.0, false, 'LewdComStrategyTick', self);
		Screen.SetTimer(5.0, true, 'LewdComStrategyTick', self);
	}
}

simulated function LewdComStrategyTick()
{
	class'LewdComStrategyCapture'.static.LewdComStrategyTick();
}

defaultproperties
{
	ScreenClass=class'UIStrategyMap'
}
