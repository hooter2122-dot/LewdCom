class X2Effect_SectoidReinforcements extends X2Effect config(LewComSettings);

var array<Name> EncounterID;
var int			Cooldown;

simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComTacticalMissionManager MissionManager;
	local ConfigurableEncounter Encounter;
	local int EncRand;
	local int SpawnTileOffset;
	local bool bFound;
	local XcomGameState GameState;

	GameState = NewGameState;

	SpawnTileOffset = 15;
	EncRand = Rand(EncounterID.Length);

	MissionManager = `TACTICALMISSIONMGR;
	foreach MissionManager.ConfigurableEncounters(Encounter)
	{
		if( EncounterID[EncRand] == Encounter.EncounterID)
		{
			bFound = true;
			break;
		}
	}

	if( bFound )
	{
		class'XComGameState_AIReinforcementSpawner'.static.InitiateReinforcements(EncounterID[EncRand],Cooldown,false,,SpawnTileOffset,GameState);
	}
}