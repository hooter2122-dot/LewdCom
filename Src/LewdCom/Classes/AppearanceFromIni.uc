class AppearanceFromIni extends Object
	config(Appearances);

struct AppearanceRow
{
	var name TemplateName;

	var bool bSetWallClimb;
	var bool bWallClimb;
	var bool bNormal;
	var bool bClimbOver;
	var bool bClimbOnto;
	var bool bClimbLadder;
	var bool bDropDown;
	var bool bGrapple;
	var bool bLanding;
	var bool bBreakWindow;
	var bool bKickDoor;
	var bool bJumpUp;
	var bool bBreakWall;
	var bool bSetGenderAlways;
	var bool bCanTakeCover;
	var bool bForceAppearance;

	var bool bAppearanceDefinesPawn;
	var bool bHasFullDefaultAppearance;

	var name nmPawn;
	var name nmHead;
	var name nmHaircut;
	var name nmBeard;
	var int iHairColor;
	var int iSkinColor;
	var int iArmorTint;
	var int iArmorTintSecondary;
	/// Use -999 in INI to mean "do not assign" if you need partial rows later.
	var int iWeaponTint;
	var int iGender;
	var name nmArms;
	/// Skirmisher modular limbs (nmLeftArm / forearms). Cleared automatically for Skirmisher pawns when bHasFullDefaultAppearance.
	var name nmLeftArm;
	var name nmEye;
	var name nmLegs;
	var name nmPatterns;
	var name nmTeeth;
	var name nmTorso;
	var name nmLeftArmDeco;
	var name nmLeftForearm;
	var name nmRightArm;
	var name nmRightArmDeco;
	var name nmRightForearm;
	var name nmTorsoDeco;
	var name nmWeaponPattern;
	var name nmVoice;

	/// Optional single extra ability (shorthand). Use '' for none. Prefer BonusAbilities for multiple.
	var name nmBonusAbility;

	/// Extra abilities merged onto the template (e.g. FacelessInit, LightningReflexes).
	var array<name> BonusAbilities;

	/// Damage types this template is immune to (e.g. Fire, Poison). Merged with existing template immunities.
	var array<name> ImmuneTypes;

	/// XS / XSoldier body weight for spawned units of this template (tactical game state).
	/// 0 = do not assign weight from this INI row. Use 1–100 for a fixed weight.
	var int iXSWeight;
};

var config array<AppearanceRow> AppearanceRows;

/// If true: Lost/Adv templates with no iXSWeight in INI get a random weight (Min/Max below).
var config bool bUseRandomWeightWhenIniHasNoWeight;
/// Applies only to the random Lost/Adv fallback, not to INI iXSWeight.
var config bool bOnlyFillMissingWeights;
var config int MinNPCWeight;
var config int MaxNPCWeight;

/// Match XSoldier MCM defaults if NPC morph looks too weak/strong vs soldiers.
var config float fXSMorphStrength;
var config int iXSWorkoutCap;
var config bool bXSGeneTherapyScale;
var config bool bXSGeneTherapyProportions;

//---------------------------------------------------------------------------------------
static function bool ApplyMatchingRow(X2CharacterTemplate CharacterTemplate)
{
	local AppearanceRow Row;
	local int i;

	if (CharacterTemplate == none)
		return false;

	for (i = 0; i < default.AppearanceRows.Length; ++i)
	{
		Row = default.AppearanceRows[i];
		if (Row.TemplateName == CharacterTemplate.DataName)
		{
			ApplyRow(CharacterTemplate, Row);
			return true;
		}
	}
	return false;
}

static function ApplyRow(X2CharacterTemplate CharacterTemplate, const out AppearanceRow Row)
{
	if (Row.bSetWallClimb)
		CharacterTemplate.bCanUse_eTraversal_WallClimb = Row.bWallClimb;
	if (Row.bNormal)
		CharacterTemplate.bCanUse_eTraversal_Normal = true;
	if (Row.bClimbOver)
		CharacterTemplate.bCanUse_eTraversal_ClimbOver = true;
	if (Row.bClimbOnto)
		CharacterTemplate.bCanUse_eTraversal_ClimbOnto = true;
	if (Row.bClimbLadder)
		CharacterTemplate.bCanUse_eTraversal_ClimbLadder = true;
	if (Row.bDropDown)
		CharacterTemplate.bCanUse_eTraversal_DropDown = true;
	if (Row.bGrapple)
		CharacterTemplate.bCanUse_eTraversal_Grapple = true;
	if (Row.bLanding)
		CharacterTemplate.bCanUse_eTraversal_Landing = true;
	if (Row.bBreakWindow)
		CharacterTemplate.bCanUse_eTraversal_BreakWindow = true;
	if (Row.bKickDoor)
		CharacterTemplate.bCanUse_eTraversal_KickDoor = true;
	if (Row.bJumpUp)
		CharacterTemplate.bCanUse_eTraversal_JumpUp = true;
	if (Row.bBreakWall)
		CharacterTemplate.bCanUse_eTraversal_BreakWall = true;
	if (Row.bSetGenderAlways)
		CharacterTemplate.bSetGenderAlways = true;
	if (Row.bCanTakeCover)
		CharacterTemplate.bCanTakeCover = true;
	if (Row.bForceAppearance)
		CharacterTemplate.bForceAppearance = true;
	if (Row.bAppearanceDefinesPawn)
		CharacterTemplate.bAppearanceDefinesPawn = true;
	if (Row.bHasFullDefaultAppearance)
		CharacterTemplate.bHasFullDefaultAppearance = true;

	if (Row.nmPawn != '')
	{
		CharacterTemplate.DefaultAppearance.nmPawn = Row.nmPawn;
		ApplyTemplateAppearancePart(CharacterTemplate, 'Head', Row.nmHead);
		ApplyTemplateAppearancePart(CharacterTemplate, 'Haircut', Row.nmHaircut);
		CharacterTemplate.DefaultAppearance.iHairColor = Row.iHairColor;
		CharacterTemplate.DefaultAppearance.iSkinColor = Row.iSkinColor;
		CharacterTemplate.DefaultAppearance.iArmorTint = Row.iArmorTint;
		CharacterTemplate.DefaultAppearance.iArmorTintSecondary = Row.iArmorTintSecondary;
		if (Row.iWeaponTint != -999)
			CharacterTemplate.DefaultAppearance.iWeaponTint = Row.iWeaponTint;
		CharacterTemplate.DefaultAppearance.iGender = Row.iGender;
		CharacterTemplate.DefaultAppearance.nmArms = Row.nmArms;
		CharacterTemplate.DefaultAppearance.nmEye = Row.nmEye;
		CharacterTemplate.DefaultAppearance.nmLegs = Row.nmLegs;
		CharacterTemplate.DefaultAppearance.nmPatterns = Row.nmPatterns;
		CharacterTemplate.DefaultAppearance.nmTeeth = Row.nmTeeth;
		CharacterTemplate.DefaultAppearance.nmTorso = Row.nmTorso;
		CharacterTemplate.DefaultAppearance.nmWeaponPattern = Row.nmWeaponPattern;
		CharacterTemplate.DefaultAppearance.nmVoice = Row.nmVoice;
	}

	ApplyTemplateAppearancePart(CharacterTemplate, 'Beard', Row.nmBeard);

	if (Row.bHasFullDefaultAppearance && UsesSkirmisherPawn(Row, CharacterTemplate))
		ClearSkirmisherModularLimbs(CharacterTemplate);

	ApplyModularLimbPart(CharacterTemplate, Row.nmLeftArm, 'LeftArm', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmLeftArmDeco, 'LeftArmDeco', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmLeftForearm, 'LeftForearm', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmRightArm, 'RightArm', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmRightArmDeco, 'RightArmDeco', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmRightForearm, 'RightForearm', Row.bHasFullDefaultAppearance);
	ApplyModularLimbPart(CharacterTemplate, Row.nmTorsoDeco, 'TorsoDeco', Row.bHasFullDefaultAppearance);

	if (Row.nmBonusAbility != '')
		AddBonusAbilityIfMissing(CharacterTemplate, Row.nmBonusAbility);

	if (Row.BonusAbilities.Length > 0)
		AddBonusAbilitiesIfMissing(CharacterTemplate, Row.BonusAbilities);

	if (Row.ImmuneTypes.Length > 0)
		AddImmuneTypesIfMissing(CharacterTemplate, Row.ImmuneTypes);

}

/// Sets head/hair/beard on template. RandomHeads / RandomHairs / RandomBeards are deferred to per-unit roll at mission start.
static function ApplyTemplateAppearancePart(X2CharacterTemplate CharacterTemplate, name PartKind, name PartKey)
{
	local name Resolved;

	if (CharacterTemplate == none || PartKey == '')
		return;

	if (class'AppearanceResourcePools'.static.IsRandomPoolKey(PartKey))
		return;

	Resolved = PartKey;
	if (Resolved == '')
		return;

	switch (PartKind)
	{
	case 'Head':
		CharacterTemplate.DefaultAppearance.nmHead = Resolved;
		break;
	case 'Haircut':
		CharacterTemplate.DefaultAppearance.nmHaircut = Resolved;
		break;
	case 'Beard':
		CharacterTemplate.DefaultAppearance.nmBeard = Resolved;
		break;
	default:
		break;
	}
}

static function ApplyModularLimbPart(X2CharacterTemplate CharacterTemplate, name PartValue, name PartKind, bool bFullAppearanceRow)
{
	if (CharacterTemplate == none)
		return;
	if (!bFullAppearanceRow && PartValue == '')
		return;

	switch (PartKind)
	{
	case 'LeftArm':
		CharacterTemplate.DefaultAppearance.nmLeftArm = PartValue;
		break;
	case 'LeftArmDeco':
		CharacterTemplate.DefaultAppearance.nmLeftArmDeco = PartValue;
		break;
	case 'LeftForearm':
		CharacterTemplate.DefaultAppearance.nmLeftForearm = PartValue;
		break;
	case 'RightArm':
		CharacterTemplate.DefaultAppearance.nmRightArm = PartValue;
		break;
	case 'RightArmDeco':
		CharacterTemplate.DefaultAppearance.nmRightArmDeco = PartValue;
		break;
	case 'RightForearm':
		CharacterTemplate.DefaultAppearance.nmRightForearm = PartValue;
		break;
	case 'TorsoDeco':
		CharacterTemplate.DefaultAppearance.nmTorsoDeco = PartValue;
		break;
	default:
		break;
	}
}

static function bool UsesSkirmisherPawn(const out AppearanceRow Row, X2CharacterTemplate CharacterTemplate)
{
	local name PawnName;

	PawnName = Row.nmPawn;
	if (PawnName == '' && CharacterTemplate != none)
		PawnName = CharacterTemplate.DefaultAppearance.nmPawn;

	return InStr(string(PawnName), "Skirmisher") != -1;
}

/// Removes vanilla Skirmisher modular arm meshes so bare Skirmisher arms (nmArms) show correctly.
static function ClearSkirmisherModularLimbs(X2CharacterTemplate CharacterTemplate)
{
	if (CharacterTemplate == none)
		return;

	CharacterTemplate.DefaultAppearance.nmLeftArm = '';
	CharacterTemplate.DefaultAppearance.nmRightArm = '';
	CharacterTemplate.DefaultAppearance.nmLeftForearm = '';
	CharacterTemplate.DefaultAppearance.nmRightForearm = '';
	CharacterTemplate.DefaultAppearance.nmLeftArmDeco = '';
	CharacterTemplate.DefaultAppearance.nmRightArmDeco = '';
	CharacterTemplate.DefaultAppearance.nmTorsoDeco = '';
}

static function bool FindRowForTemplate(name TemplateName, out AppearanceRow OutRow)
{
	local int i;

	for (i = 0; i < default.AppearanceRows.Length; ++i)
	{
		if (default.AppearanceRows[i].TemplateName == TemplateName)
		{
			OutRow = default.AppearanceRows[i];
			return true;
		}
	}
	return false;
}

static function bool RowUsesRandomAppearance(const out AppearanceRow Row)
{
	return class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmHead)
		|| class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmHaircut)
		|| class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmBeard);
}

static function bool UnitHasRandomAppearanceRolled(XComGameState_Unit UnitState)
{
	local UnitValue UV;

	if (UnitState == none)
		return false;
	UnitState.GetUnitValue('LewdRandApp', UV);
	return int(UV.fValue) != 0;
}

static function MarkUnitRandomAppearanceRolled(XComGameState_Unit UnitState)
{
	if (UnitState != none)
		UnitState.SetUnitFloatValue('LewdRandApp', 1, eCleanup_Never);
}

static function TAppearance BuildRandomAppearanceForRow(const out AppearanceRow Row, const out TAppearance BaseAppearance)
{
	local TAppearance App;

	App = BaseAppearance;

	if (class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmHead))
		App.nmHead = class'AppearanceResourcePools'.static.PickRandomFromPool(Row.nmHead);
	if (class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmHaircut))
		App.nmHaircut = class'AppearanceResourcePools'.static.PickRandomFromPool(Row.nmHaircut);
	if (class'AppearanceResourcePools'.static.IsRandomPoolKey(Row.nmBeard))
		App.nmBeard = class'AppearanceResourcePools'.static.PickRandomFromPool(Row.nmBeard);

	return App;
}

static function ApplyRandomAppearanceOnUnitObject(XComGameState_Unit UnitState, const out AppearanceRow Row)
{
	local TAppearance App;
	local XComHumanPawn HumanPawn;
	local XGUnit Vis;

	if (UnitState == none || !RowUsesRandomAppearance(Row))
		return;

	if (UnitHasRandomAppearanceRolled(UnitState))
		return;

	App = BuildRandomAppearanceForRow(Row, UnitState.kAppearance);
	UnitState.kAppearance = App;
	MarkUnitRandomAppearanceRolled(UnitState);

	Vis = XGUnit(UnitState.GetVisualizer());
	if (Vis == none)
		return;

	HumanPawn = XComHumanPawn(Vis.GetPawn());
	if (HumanPawn != none)
		HumanPawn.SetAppearance(App);
}

static function ApplyRandomAppearancesInContainer(XComGameState Container)
{
	local XComGameState_Unit UnitIter;
	local AppearanceRow Row;

	if (Container == none)
		return;

	foreach Container.IterateByClassType(class'XComGameState_Unit', UnitIter)
	{
		if (UnitIter == none)
			continue;
		if (!FindRowForTemplate(UnitIter.GetMyTemplateName(), Row))
			continue;
		if (!RowUsesRandomAppearance(Row))
			continue;

		ApplyRandomAppearanceOnUnitObject(
			XComGameState_Unit(Container.ModifyStateObject(class'XComGameState_Unit', UnitIter.ObjectID)),
			Row);
	}
}

static function ApplyRandomAppearancesInHistory()
{
	local XComGameStateHistory History;
	local XComGameState ChangeContainer;
	local XComGameState_Unit UnitIter, NewUnit;
	local AppearanceRow Row;
	local bool bAny;

	History = `XCOMHISTORY;
	if (History == none || History.GetNumGameStates() == 0)
		return;

	ChangeContainer = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Random appearance from INI pools");
	bAny = false;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitIter)
	{
		if (UnitIter == none || UnitHasRandomAppearanceRolled(UnitIter))
			continue;
		if (!FindRowForTemplate(UnitIter.GetMyTemplateName(), Row))
			continue;
		if (!RowUsesRandomAppearance(Row))
			continue;

		NewUnit = XComGameState_Unit(ChangeContainer.ModifyStateObject(class'XComGameState_Unit', UnitIter.ObjectID));
		ApplyRandomAppearanceOnUnitObject(NewUnit, Row);
		bAny = true;
	}

	if (bAny)
		History.AddGameStateToHistory(ChangeContainer);
	else
		History.CleanupPendingGameState(ChangeContainer);
}

static function AddBonusAbilityIfMissing(X2CharacterTemplate CharacterTemplate, name BonusAbility)
{
	local int i;

	if (CharacterTemplate == none || BonusAbility == '')
		return;

	for (i = 0; i < CharacterTemplate.Abilities.Length; ++i)
	{
		if (CharacterTemplate.Abilities[i] == BonusAbility)
			return;
	}
	CharacterTemplate.Abilities.AddItem(BonusAbility);
}

static function AddBonusAbilitiesIfMissing(X2CharacterTemplate CharacterTemplate, const out array<name> AbilitiesToAdd)
{
	local name Ability;

	if (CharacterTemplate == none || AbilitiesToAdd.Length == 0)
		return;

	foreach AbilitiesToAdd(Ability)
		AddBonusAbilityIfMissing(CharacterTemplate, Ability);
}

static function AddImmuneTypesIfMissing(X2CharacterTemplate CharacterTemplate, const out array<name> ImmuneTypesToAdd)
{
	local int i;
	local name ImmuneType;

	if (CharacterTemplate == none || ImmuneTypesToAdd.Length == 0)
		return;

	foreach ImmuneTypesToAdd(ImmuneType)
	{
		if (ImmuneType == '')
			continue;

		for (i = 0; i < CharacterTemplate.ImmuneTypes.Length; ++i)
		{
			if (CharacterTemplate.ImmuneTypes[i] == ImmuneType)
				break;
		}
		if (i == CharacterTemplate.ImmuneTypes.Length)
			CharacterTemplate.ImmuneTypes.AddItem(ImmuneType);
	}
}

/// 0 = this template has no INI weight (or row says iXSWeight=0). Otherwise 1–100.
static function int GetXSWeightForTemplate(name TemplateName)
{
	local int i;

	for (i = 0; i < default.AppearanceRows.Length; ++i)
	{
		if (default.AppearanceRows[i].TemplateName == TemplateName)
			return Clamp(default.AppearanceRows[i].iXSWeight, 0, 100);
	}
	return 0;
}

//---------------------------------------------------------------------------------------
// XS weight at tactical runtime (uses iXSWeight from AppearanceRows + optional random).
//---------------------------------------------------------------------------------------

static function ApplyXSWeightsInContainer(XComGameState Container)
{
	local XComGameState_Unit UnitIter;
	local int wIni;

	if (Container == none)
		return;

	foreach Container.IterateByClassType(class'XComGameState_Unit', UnitIter)
	{
		if (UnitIter == none)
			continue;

		wIni = GetXSWeightForTemplate(UnitIter.GetMyTemplateName());
		if (wIni >= 1 && wIni <= 100)
		{
			if (GetMuscularInt(UnitIter) != wIni)
				SetXSWeightOnUnitInContainer(Container, UnitIter, wIni);
			continue;
		}

		if (default.bUseRandomWeightWhenIniHasNoWeight && IsLostOrAdventTemplate(UnitIter.GetMyTemplateName()))
		{
			if (default.bOnlyFillMissingWeights && HasNonZeroMuscular(UnitIter))
				continue;
			SetXSWeightOnUnitInContainer(Container, UnitIter, PickRandomNPCWeight());
		}
	}
}

static function ApplyXSWeightsInHistory()
{
	local XComGameStateHistory History;
	local XComGameState ChangeContainer;
	local XComGameState_Unit UnitIter, NewUnit, UAfter;
	local int wIni, Weight;
	local bool bAny;
	local array<int> ChangedObjectIDs, VisualSyncedObjectIDs;
	local int i;

	History = `XCOMHISTORY;
	if (History == none || History.GetNumGameStates() == 0)
		return;

	ChangeContainer = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("XS weights from INI");
	bAny = false;
	ChangedObjectIDs.Length = 0;
	VisualSyncedObjectIDs.Length = 0;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitIter)
	{
		if (UnitIter == none)
			continue;

		wIni = GetXSWeightForTemplate(UnitIter.GetMyTemplateName());
		if (wIni >= 1 && wIni <= 100)
		{
			if (GetMuscularInt(UnitIter) == wIni)
				continue;
			NewUnit = XComGameState_Unit(ChangeContainer.ModifyStateObject(class'XComGameState_Unit', UnitIter.ObjectID));
			SetXSWeightOnUnitObject(NewUnit, wIni);
			ChangedObjectIDs.AddItem(UnitIter.ObjectID);
			bAny = true;
			continue;
		}

		if (default.bUseRandomWeightWhenIniHasNoWeight && IsLostOrAdventTemplate(UnitIter.GetMyTemplateName()))
		{
			if (default.bOnlyFillMissingWeights && HasNonZeroMuscular(UnitIter))
				continue;
			NewUnit = XComGameState_Unit(ChangeContainer.ModifyStateObject(class'XComGameState_Unit', UnitIter.ObjectID));
			SetXSWeightOnUnitObject(NewUnit, PickRandomNPCWeight());
			ChangedObjectIDs.AddItem(UnitIter.ObjectID);
			bAny = true;
		}
	}

	if (bAny)
	{
		History.AddGameStateToHistory(ChangeContainer);

		for (i = 0; i < ChangedObjectIDs.Length; ++i)
		{
			UAfter = XComGameState_Unit(History.GetGameStateForObjectID(ChangedObjectIDs[i]));
			if (UAfter == none)
				continue;
			Weight = GetMuscularInt(UAfter);
			if (Weight > 0 && ApplyXSWeightVisualOnUnit(UAfter, Weight))
				VisualSyncedObjectIDs.AddItem(ChangedObjectIDs[i]);
		}

		CommitXSWeightVisualSyncedFlags(History, VisualSyncedObjectIDs);
	}
	else
		History.CleanupPendingGameState(ChangeContainer);
}

static function CommitXSWeightVisualSyncedFlags(XComGameStateHistory History, const out array<int> ObjectIDs)
{
	local XComGameState ChangeContainer;
	local XComGameState_Unit MutableUnit;
	local int ObjectID;

	if (History == none || ObjectIDs.Length == 0)
		return;

	ChangeContainer = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("XS weight visuals applied");
	foreach ObjectIDs(ObjectID)
	{
		MutableUnit = XComGameState_Unit(ChangeContainer.ModifyStateObject(class'XComGameState_Unit', ObjectID));
		if (MutableUnit != none)
			MutableUnit.SetUnitFloatValue('LewdXSWeightVis', 1, eCleanup_Never);
	}
	History.AddGameStateToHistory(ChangeContainer);
}

/// Units with Muscular set in OnPreMission / a prior pass but mesh not yet morphed (LewdXSWeightVis unset).
static function ProcessPendingXSWeightVisualSync()
{
	local XComGameStateHistory History;
	local XComGameState_Unit UnitState;
	local array<int> MarkSyncedObjectIDs;
	local int Weight, ObjectID;

	History = `XCOMHISTORY;
	if (History == none)
		return;

	MarkSyncedObjectIDs.Length = 0;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (UnitState == none)
			continue;

		Weight = GetMuscularInt(UnitState);
		if (Weight <= 0)
			continue;

		if (!NeedsXSWeightVisualSync(UnitState))
			continue;

		if (UnitState.GetVisualizer() == none)
			continue;

		if (ApplyXSWeightVisualOnUnit(UnitState, Weight))
			MarkSyncedObjectIDs.AddItem(UnitState.ObjectID);
	}

	if (MarkSyncedObjectIDs.Length == 0)
		return;

	CommitXSWeightVisualSyncedFlags(History, MarkSyncedObjectIDs);
}

/// Apply XS-style morph on a live human pawn (no XSoldier .uc compile dependency).
static function bool ApplyXSWeightOnHumanPawn(XComHumanPawn HumanPawn, int Weight)
{
	local AnimNode MuscularSequence;
	local SkelControlBase HeadController, HandsController;
	local float fMorphStrength, fScale;
	local int iWorkoutCap;
	local vector Scale;

	if (HumanPawn == none || Weight < 1 || HumanPawn.Mesh == none || HumanPawn.Mesh.Animations == none)
		return false;

	fMorphStrength = default.fXSMorphStrength;
	iWorkoutCap = default.iXSWorkoutCap;
	if (iWorkoutCap < 1)
		iWorkoutCap = 100;

	MuscularSequence = HumanPawn.Mesh.Animations.FindAnimNode('Muscular');
	if (MuscularSequence == none)
		return false;

	HeadController = HumanPawn.Mesh.FindSkelControl('HeadScale');
	HandsController = HumanPawn.Mesh.FindSkelControl('HandsScale');

	if (Weight > iWorkoutCap && default.bXSGeneTherapyScale)
	{
		fScale = 1.0 + (float(Weight - iWorkoutCap) * fMorphStrength / 750.0);
		Scale.X = fScale;
		Scale.Y = fScale;
		Scale.Z = fScale;
		HumanPawn.Mesh.SetScale3D(Scale);
	}
	else
	{
		Scale.X = 1.0;
		Scale.Y = 1.0;
		Scale.Z = 1.0;
		HumanPawn.Mesh.SetScale3D(Scale);
	}

	if (Weight > iWorkoutCap && default.bXSGeneTherapyProportions)
	{
		if (HeadController != none)
			HeadController.BoneScale = 1.0 - (float(Weight - iWorkoutCap) * fMorphStrength / 4000.0);
		if (HandsController != none)
			HandsController.BoneScale = 1.0 + (float(Weight - iWorkoutCap) * fMorphStrength / 1000.0);
	}
	else
	{
		if (HeadController != none)
			HeadController.BoneScale = 1.0;
		if (HandsController != none)
			HandsController.BoneScale = 1.0;
	}

	AnimNodeSequence(MuscularSequence).PlayAnim(false, 1.0, float(Weight) * fMorphStrength);
	AnimNodeSequence(MuscularSequence).StopAnim();
	return true;
}

static function bool ApplyXSWeightVisualOnUnit(XComGameState_Unit UnitState, int Weight)
{
	local XGUnit Vis;
	local XComHumanPawn HumanPawn;

	if (UnitState == none || Weight < 1)
		return false;

	if (GetMuscularInt(UnitState) != Weight)
		UnitState.SetUnitFloatValue('Muscular', float(Weight), eCleanup_Never);

	Vis = XGUnit(UnitState.GetVisualizer());
	if (Vis == none)
		return false;

	HumanPawn = XComHumanPawn(Vis.GetPawn());
	return ApplyXSWeightOnHumanPawn(HumanPawn, Weight);
}

static function bool NeedsXSWeightVisualSync(XComGameState_Unit UnitState)
{
	local UnitValue UV;

	if (UnitState == none)
		return false;

	UnitState.GetUnitValue('LewdXSWeightVis', UV);
	return int(UV.fValue) == 0;
}

static function int GetMuscularInt(XComGameState_Unit UnitState)
{
	local UnitValue UV;

	if (UnitState == none)
		return 0;
	UnitState.GetUnitValue('Muscular', UV);
	return int(UV.fValue);
}

static function bool IsLostOrAdventTemplate(name TemplateName)
{
	local string s;

	s = string(TemplateName);
	if (Len(s) >= 7 && Left(s, 7) == "TheLost")
		return true;
	if (Len(s) >= 3 && Left(s, 3) == "Adv")
		return true;
	if (Len(s) >= 7 && Left(s, 7) == "Sectoid")
		return true;
	if (Len(s) >= 8 && Left(s, 8) == "PsiZombie")
		return true;
	if (Len(s) >= 14 && Left(s, 14) == "ShadowbindUnit")
		return true;
	if (Len(s) >= 8 && Left(s, 8) == "Spectral")
		return true;
	if (Len(s) >= 7 && Left(s, 7) == "BioLost")
		return true;
	if (Len(s) >= 7 && Left(s, 7) == "Spectre")
		return true;
	if (Len(s) >= 3 && Left(s, 3) == "Psi")
		return true;
	if (Len(s) >= 8 && Right(s, 8) == "Civilian")
		return true;
	if (Len(s) >= 8 && Left(s, 8) == "Civilian")
		return true;		
	return false;
}

static function bool HasNonZeroMuscular(XComGameState_Unit UnitState)
{
	return GetMuscularInt(UnitState) != 0;
}

static function int PickRandomNPCWeight()
{
	local int lo, hi, span;

	lo = default.MinNPCWeight;
	hi = default.MaxNPCWeight;
	if (lo < 1)
		lo = 1;
	if (hi > 100)
		hi = 100;
	if (hi < lo)
		hi = lo;

	span = hi - lo + 1;
	return lo + Rand(span);
}

static function SetXSWeightOnUnitInContainer(XComGameState Container, XComGameState_Unit UnitInHistory, int Weight)
{
	local XComGameState_Unit MutableUnit;

	MutableUnit = XComGameState_Unit(Container.ModifyStateObject(class'XComGameState_Unit', UnitInHistory.ObjectID));
	SetXSWeightOnUnitObject(MutableUnit, Clamp(Weight, 1, 100));
}

static function SetXSWeightOnUnitObject(XComGameState_Unit UnitState, int Weight)
{
	if (UnitState == none)
		return;

	// XS reads Muscular on spawn; live morph uses ApplyXSWeightOnHumanPawn in ApplyXSWeightVisualOnUnit.
	UnitState.SetUnitFloatValue('Muscular', float(Weight), eCleanup_Never);
	UnitState.SetUnitFloatValue('LewdXSWeightVis', 0, eCleanup_Never);
}

defaultproperties
{
	bUseRandomWeightWhenIniHasNoWeight=true
	bOnlyFillMissingWeights=true
	MinNPCWeight=15
	MaxNPCWeight=85
	fXSMorphStrength=0.01
	iXSWorkoutCap=100
	bXSGeneTherapyScale=false
	bXSGeneTherapyProportions=false
}
