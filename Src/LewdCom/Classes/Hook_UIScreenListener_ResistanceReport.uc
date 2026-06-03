class Hook_UIScreenListener_ResistanceReport extends UIScreenListener;

event OnInit(UIScreen Screen)
{
	if (UIResistanceReport(Screen) != none)
	{
		class'LewdComStrategyCapture'.static.OnResistanceReportOpened();
	}
}

defaultproperties
{
	ScreenClass=class'UIResistanceReport'
}
