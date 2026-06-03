class X2Condition_Gender extends X2Condition;


var bool TargetFemale;
var bool TargetMale;


event name CallMeetsCondition(XComGameState_BaseObject kTarget)
{
	local XComGameState_Unit UnitState;
	local XComHumanPawn HumawnPawn;
	local XGUnit UnitVisualizer;
	local bool bTargetIsFemale;

	UnitState = XComGameState_Unit(kTarget);

	if( UnitState == none ) 
	{
		return 'AA_NotAUnit';
	}

	UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	HumawnPawn = XComHumanPawn(UnitVisualizer.GetPawn());
	bTargetIsFemale = HumawnPawn.IsFemale();


	if(bTargetIsFemale && TargetFemale) 
	{
		return 'AA_Success';
	}

	if(!bTargetIsFemale && TargetMale) 
	{
		return 'AA_Success';
	}
	return 'AA_BadGender';
}




DefaultProperties
{
	TargetFemale=true
	TargetMale=true
}
