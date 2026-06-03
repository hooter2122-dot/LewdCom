class LewdComStrategyCapture extends XComGameState_BaseObject config(LewComSettings);

const RANK_LIEUTENANT = 4;
const RESCUE_STYLE_COUNCIL = 0;
const RESCUE_STYLE_GUERILLA_COMPOUND = 1;

var config bool bEnableMonthlyRandomCapture;
var config int MonthlyCaptureChancePercent;
var config bool bConvertCouncilMissionToRescue;
var config int CompoundRescueChancePercent;

var int LastProcessedMonthKey;
var bool bForceCouncilRescueThisMonth;
var int PendingRescueStyle;
var StateObjectReference PendingRescueSoldierRef;

static function LewdComStrategyCapture GetCampaignState(optional XComGameState UseContainer)
{
	local XComGameStateHistory History;
	local LewdComStrategyCapture CampaignState;

	if (UseContainer != none)
	{
		foreach UseContainer.IterateByClassType(class'LewdComStrategyCapture', CampaignState)
		{
			return CampaignState;
		}
	}

	History = `XCOMHISTORY;
	foreach History.IterateByClassType(class'LewdComStrategyCapture', CampaignState)
	{
		return CampaignState;
	}

	return none;
}

static function LewdComStrategyCapture GetOrCreateCampaignState(XComGameState NewGameState)
{
	local LewdComStrategyCapture CampaignState;

	CampaignState = GetCampaignState(NewGameState);
	if (CampaignState == none)
	{
		CampaignState = LewdComStrategyCapture(
			NewGameState.CreateNewStateObject(class'LewdComStrategyCapture'));
	}

	return CampaignState;
}

static function int GetCurrentMonthKey()
{
	local TDateTime CurrentTime;

	CurrentTime = class'XComGameState_GeoscapeEntity'.static.GetCurrentTime();
	return CurrentTime.m_iYear * 100 + CurrentTime.m_iMonth;
}

static function bool IsEnabled()
{
	return default.bEnableMonthlyRandomCapture && default.MonthlyCaptureChancePercent > 0;
}

static function bool ShouldConvertCouncil()
{
	return default.bConvertCouncilMissionToRescue;
}

//---------------------------------------------------------------------------------------
// Called from UIResistanceReport when the monthly report opens (new month).
//---------------------------------------------------------------------------------------
static function OnResistanceReportOpened()
{
	local XComGameState NewGameState;
	local LewdComStrategyCapture CampaignState;
	local int MonthKey;

	if (!IsEnabled())
	{
		return;
	}

	MonthKey = GetCurrentMonthKey();
	CampaignState = GetCampaignState();
	if (CampaignState != none && CampaignState.LastProcessedMonthKey == MonthKey)
	{
		return;
	}

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState(
		"LewdCom Monthly Capture Roll");
	TryMonthlyRandomCapture(NewGameState, MonthKey);
	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
}

//---------------------------------------------------------------------------------------
static function LewdComStrategyTick()
{
	local XComGameState NewGameState;

	if (!ShouldConvertCouncil())
	{
		return;
	}

	if (!HasPendingCouncilRescue())
	{
		return;
	}

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState(
		"LewdCom Rescue Mission Conversion");
	TryConvertPendingRescueMission(NewGameState);
	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
}

static function bool HasPendingCouncilRescue()
{
	local LewdComStrategyCapture CampaignState;

	CampaignState = GetCampaignState();
	return CampaignState != none && CampaignState.bForceCouncilRescueThisMonth;
}

static function TryMonthlyRandomCapture(XComGameState NewGameState, int MonthKey)
{
	local LewdComStrategyCapture CampaignState;
	local XComGameState_Unit SoldierToCapture;
	local StateObjectReference EmptySoldierRef;
	local int Roll;

	CampaignState = GetOrCreateCampaignState(NewGameState);
	CampaignState = LewdComStrategyCapture(
		NewGameState.ModifyStateObject(class'LewdComStrategyCapture', CampaignState.ObjectID));

	CampaignState.LastProcessedMonthKey = MonthKey;
	CampaignState.bForceCouncilRescueThisMonth = false;
	CampaignState.PendingRescueStyle = RESCUE_STYLE_COUNCIL;
	CampaignState.PendingRescueSoldierRef = EmptySoldierRef;

	Roll = `SYNC_RAND_STATIC(100);
	if (Roll >= default.MonthlyCaptureChancePercent)
	{
		return;
	}

	SoldierToCapture = PickRandomSoldierBelowLieutenant(NewGameState);
	if (SoldierToCapture == none)
	{
		return;
	}

	CaptureSoldierForAliens(NewGameState, SoldierToCapture);

	if (ShouldConvertCouncil())
	{
		CampaignState.bForceCouncilRescueThisMonth = true;
		CampaignState.PendingRescueStyle = RollPendingRescueStyle();
		CampaignState.PendingRescueSoldierRef = SoldierToCapture.GetReference();
	}

	`LOG("LewdCom: captured" @ SoldierToCapture.GetFullName() @ "for monthly rescue hook.",, 'LewdComStrategy');
}

static function XComGameState_Unit PickRandomSoldierBelowLieutenant(XComGameState NewGameState)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local XComGameState_Unit UnitState;
	local StateObjectReference UnitRef;
	local array<XComGameState_Unit> Candidates;
	local int PickIndex;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(
		History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));

	if (XComHQ == none)
	{
		return none;
	}

	foreach XComHQ.Crew(UnitRef)
	{
		UnitState = XComGameState_Unit(History.GetGameStateForObjectID(UnitRef.ObjectID));
		if (IsEligibleForRandomCapture(UnitState))
		{
			Candidates.AddItem(UnitState);
		}
	}

	if (Candidates.Length == 0)
	{
		return none;
	}

	PickIndex = `SYNC_RAND_STATIC(Candidates.Length);
	UnitState = Candidates[PickIndex];
	return UnitState;
}

static function bool IsEligibleForRandomCapture(XComGameState_Unit UnitState)
{
	local XComGameState_HeadquartersAlien AlienHQ;

	if (UnitState == none || !UnitState.IsSoldier())
	{
		return false;
	}

	if (!UnitState.IsAlive() || UnitState.IsDead() || UnitState.bCaptured)
	{
		return false;
	}

	if (UnitState.GetRank() >= RANK_LIEUTENANT)
	{
		return false;
	}

	if (UnitState.GetStatus() != eStatus_Active)
	{
		return false;
	}

	AlienHQ = XComGameState_HeadquartersAlien(
		`XCOMHISTORY.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersAlien'));
	if (AlienHQ != none
		&& AlienHQ.CapturedSoldiers.Find('ObjectID', UnitState.ObjectID) != INDEX_NONE)
	{
		return false;
	}

	return true;
}

static function CaptureSoldierForAliens(XComGameState NewGameState, XComGameState_Unit UnitState)
{
	local XComGameState_HeadquartersAlien AlienHQ;
	local StateObjectReference UnitRef;

	UnitRef = UnitState.GetReference();
	UnitState = XComGameState_Unit(
		NewGameState.ModifyStateObject(class'XComGameState_Unit', UnitRef.ObjectID));
	UnitState.bCaptured = true;

	AlienHQ = XComGameState_HeadquartersAlien(
		NewGameState.ModifyStateObject(
			class'XComGameState_HeadquartersAlien',
			XComGameState_HeadquartersAlien(
				`XCOMHISTORY.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersAlien')).ObjectID));

	if (AlienHQ.CapturedSoldiers.Find('ObjectID', UnitRef.ObjectID) == INDEX_NONE)
	{
		AlienHQ.CapturedSoldiers.AddItem(UnitRef);
	}
}

static function int RollPendingRescueStyle()
{
	if (`SYNC_RAND_STATIC(100) < default.CompoundRescueChancePercent)
	{
		return RESCUE_STYLE_GUERILLA_COMPOUND;
	}

	return RESCUE_STYLE_COUNCIL;
}

static function name GetPendingRescueMissionSource()
{
	if (GetCampaignState().PendingRescueStyle == RESCUE_STYLE_GUERILLA_COMPOUND)
	{
		return 'MissionSource_GuerillaOp';
	}

	return 'MissionSource_Council';
}

static function TryConvertPendingRescueMission(XComGameState NewGameState)
{
	local XComGameStateHistory History;
	local XComGameState_MissionSite MissionSite;
	local LewdComStrategyCapture CampaignState;
	local name MissionSourceName;
	local bool bConverted, bCompoundInfiltration;

	if (!HasPendingCouncilRescue())
	{
		return;
	}

	MissionSourceName = GetPendingRescueMissionSource();
	bCompoundInfiltration = (MissionSourceName == 'MissionSource_GuerillaOp');
	History = `XCOMHISTORY;

	foreach History.IterateByClassType(class'XComGameState_MissionSite', MissionSite)
	{
		if (MissionSite.Available
			&& MissionSite.GetMissionSource().DataName == MissionSourceName
			&& ConvertMissionSiteToRescue(MissionSite, NewGameState, bCompoundInfiltration))
		{
			bConverted = true;
			break;
		}
	}

	if (bConverted)
	{
		CampaignState = GetOrCreateCampaignState(NewGameState);
		CampaignState = LewdComStrategyCapture(
			NewGameState.ModifyStateObject(class'LewdComStrategyCapture', CampaignState.ObjectID));
		CampaignState.bForceCouncilRescueThisMonth = false;

		if (bCompoundInfiltration)
		{
			`LOG("LewdCom: converted Guerilla Op to compound infiltration rescue (Shadow Squad).",, 'LewdComStrategy');
		}
		else
		{
			`LOG("LewdCom: converted Council mission to Rescue VIP.",, 'LewdComStrategy');
		}
	}
}

static function bool ConvertMissionSiteToRescue(
	XComGameState_MissionSite MissionSite,
	XComGameState NewGameState,
	bool bCompoundInfiltration)
{
	local X2StrategyElementTemplateManager StratMgr;
	local X2RewardTemplate RewardTemplate;
	local XComGameState_Reward RewardState;
	local XComGameState_MissionSite ModifiedSite;

	if (MissionSite == none || MissionSite.GeneratedMission.Mission.sType == "")
	{
		return false;
	}

	if (MissionSite.GetRewardType().DataName == 'Reward_SoldierCaptured')
	{
		if (bCompoundInfiltration
			== (MissionSite.GeneratedMission.Mission.MissionFamily == "Compound"))
		{
			return true;
		}
	}

	StratMgr = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager();
	RewardTemplate = X2RewardTemplate(
		StratMgr.FindStrategyElementTemplate('Reward_SoldierCaptured'));
	if (RewardTemplate == none)
	{
		return false;
	}

	ModifiedSite = XComGameState_MissionSite(
		NewGameState.ModifyStateObject(class'XComGameState_MissionSite', MissionSite.ObjectID));
	ModifiedSite.CleanUpRewards(NewGameState);

	RewardState = RewardTemplate.CreateInstanceFromTemplate(NewGameState);
	RewardTemplate.GenerateRewardFn(RewardState, NewGameState);

	ModifiedSite.Rewards.Length = 0;
	ModifiedSite.Rewards.AddItem(RewardState.GetReference());

	ModifiedSite.ExcludeMissionFamilies.Length = 0;
	if (bCompoundInfiltration)
	{
		ModifiedSite.ExcludeMissionFamilies.AddItem("Rescue");
	}
	else
	{
		ModifiedSite.ExcludeMissionFamilies.AddItem("Compound");
	}

	ModifiedSite.SetMissionData(RewardTemplate, false, 0);

	if (bCompoundInfiltration
		&& ModifiedSite.GeneratedMission.SitReps.Find('ShadowSquad') == INDEX_NONE)
	{
		ModifiedSite.GeneratedMission.SitReps.AddItem('ShadowSquad');
	}

	return true;
}

static function EnsureCampaignStateExists()
{
	local XComGameState NewGameState;

	if (GetCampaignState() != none)
	{
		return;
	}

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState(
		"LewdCom Init Campaign State");
	GetOrCreateCampaignState(NewGameState);
	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
}

defaultproperties
{
	bEnableMonthlyRandomCapture=true
	MonthlyCaptureChancePercent=15
	bConvertCouncilMissionToRescue=true
	CompoundRescueChancePercent=50
}
