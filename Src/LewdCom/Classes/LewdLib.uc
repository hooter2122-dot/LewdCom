// This is an Unreal Script


class LewdLib extends Object config(Lewd);


struct LEWDLoopAnimInfo
{
	var name TransitionAnim;
	var name LoopAnim;
};

struct LEWDAnimInfo
{
	var name Alien;
	
	var name SourceBeginAnim;
	var array<LEWDLoopAnimInfo> SourceLoopAnims;
	var name SourceEndAnim;
	
	var name TargetBeginAnim;
	var array<LEWDLoopAnimInfo> TargetLoopAnims;
	var name TargetEndAnim;
};

var config array<LEWDAnimInfo> LewdAnims;

var config name Torso_F;
var config name Legs_F;
var config name Arms_F;
	 
var config name Torso_M;
var config name Legs_M;
var config name Arms_M;

static function LogActivity(string Message)
{
	`LOG("[LewdComExpanded] " $ Message,, 'LewdComExpanded');
}


static function SetClothesRemoved(bool bRemoved, XComGameState_Unit UnitState)
{
	local XComHumanPawn HumanPawn;
	local XComUnitPawn UnitPawn;
	local XGUnit UnitVisualizer;
	local string FirstName;
	
	if (ShouldExcludeFromSexNudeSwap(UnitState))
    {
        return;
    }

	UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	FirstName = UnitState.GetFirstName();
	if(UnitVisualizer == none) {
		
		LogActivity("SetClothesRemoved:: No unitvisualizer for " $ FirstName);
		return;
	}
	
	UnitPawn = UnitVisualizer.GetPawn();
	HumanPawn = XComHumanPawn(UnitPawn);
	if(HumanPawn != none) 
	{
		if(bRemoved) 
		{
			SetClothesRemovedPawn(HumanPawn, UnitState);
		} 
		else 
		{
			// Resets appearance, since the nude appearance was only on the visualizer, not on the unit's state
			LogActivity("Resetting clothes on " $ FirstName);
			HumanPawn.SetAppearance(UnitState.kAppearance);
			UnitPawn.HideAllAttachments(false);
		}
	}
	else
	{
		LogActivity("SetClothesRemoved:: Pawn is not XComHumanPawn for " $ FirstName @ string(UnitState.GetMyTemplateName()));
	}

}

// Applies nude body parts on the visualizer only (UnitState.kAppearance is unchanged for restore).
static function SetClothesRemovedPawn(XComHumanPawn HumanPawn, XComGameState_Unit UnitState)
{
	local TAppearance kAppearance;
	local bool bForceAdventMaleNude;

	LogActivity("Removing clothes on pawn for " $ string(UnitState.GetMyTemplateName()));

	bForceAdventMaleNude = ShouldForceAdventMaleNude(UnitState);

	// Use game-state appearance so restore matches what the unit had before sex.
	kAppearance = UnitState.kAppearance;

	if (bForceAdventMaleNude)
	{
		ApplyConfiguredMaleNudeParts(kAppearance);
	}
	else if(HumanPawn.IsFemale()) 
	{
		kAppearance.nmTorso = default.Torso_F != '' ? default.Torso_F : kAppearance.nmTorso;
		kAppearance.nmLegs  = default.Legs_F  != '' ? default.Legs_F  : kAppearance.nmLegs;
		kAppearance.nmArms  = default.Arms_F  != '' ? default.Arms_F  : kAppearance.nmArms;
	}
	else 
	{
		ApplyConfiguredMaleNudeParts(kAppearance);
	}

	ClearArmorDecoFromAppearance(kAppearance);
	HumanPawn.SetAppearance(kAppearance);
	HumanPawn.HideAllAttachments(true);
}

static function ApplyConfiguredMaleNudeParts(out TAppearance kAppearance)
{
	kAppearance.nmTorso = default.Torso_M != '' ? default.Torso_M : 'XSoldier_BareTorso_M';
	kAppearance.nmLegs  = default.Legs_M  != '' ? default.Legs_M  : 'XSoldier_BareLegs_M';
	kAppearance.nmArms  = default.Arms_M  != '' ? default.Arms_M  : 'XSoldier_BareArms_M';
}

static function ClearArmorDecoFromAppearance(out TAppearance kAppearance)
{
	kAppearance.nmTorsoDeco = '';
	kAppearance.nmLeftArmDeco = '';
	kAppearance.nmRightArmDeco = '';
	kAppearance.nmLeftArm = '';
	kAppearance.nmRightArm = '';
	kAppearance.nmLeftForearm = '';
	kAppearance.nmRightForearm = '';
	kAppearance.nmHelmet = '';
	kAppearance.nmFacePropLower = '';
	kAppearance.nmFacePropUpper = '';
}

static function bool ShouldExcludeFromSexNudeSwap(XComGameState_Unit UnitState)
{
    local string TemplateName;

    if (UnitState == none)
    {
        return true;
    }

    TemplateName = string(UnitState.GetMyTemplateName());

    // Berserker and Faceless use custom pawn meshes; never run the human nude swap on them.
    return Left(TemplateName, 9) == "Berserker"
         || TemplateName == "BioZerker"
         || Left(TemplateName, 8) == "Faceless"
         || Left(TemplateName, 11) == "BioFaceless"
         || Left(TemplateName, 8) == "Shoggoth";
}

static function bool ShouldForceAdventMaleNude(XComGameState_Unit UnitState)
{
	local string TemplateName;

    if (UnitState == none || ShouldExcludeFromSexNudeSwap(UnitState))
 	{
		return false;
	}

	TemplateName = string(UnitState.GetMyTemplateName());

	// Covers ADVENT and ADVENT-like templates that this mod gives Sex ability to.
	return Left(TemplateName, 3) == "Adv"
		|| Left(TemplateName, 6) == "Advent"
		|| Left(TemplateName, 7) == "Spectre"
		|| Left(TemplateName, 8) == "Spectral"
		|| Left(TemplateName, 6) == "Shadow"
		|| Left(TemplateName, 7) == "Sectoid"
		|| Left(TemplateName, 3) == "Psi";
}



static function SetWeaponsHidden(bool bHide, XComGameState_Unit UnitState)
{
	local XGUnit UnitVisualizer;
	local XComWeapon Weapon;
	local array<XGWeapon> Weapons;
	local SkeletalMeshComponent WeaponMeshComp;
	local SkeletalMeshComponent AttachedMeshComp;
	local float CullDistance;
	local int i; // Array iterator

	LogActivity("SetWeaponsHidden(" $ string(bHide) $ ")");

	UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	UnitVisualizer.GetInventory().GetWeapons(Weapons);
	CullDistance = bHide ? 0.001 : 0.0; // 0 is always visible, I think 

	for(i = 0; i < Weapons.Length; i++)
	{
		// Hide/Show Main weapon mesh
		Weapon = XComWeapon(Weapons[i].m_kEntity);
		Weapon.Mesh.SetCullDistance(CullDistance);
				
		// Hide/Show Attachments
		WeaponMeshComp = SkeletalMeshComponent(Weapon.Mesh);
		foreach WeaponMeshComp.AttachedComponents( class'SkeletalMeshComponent', AttachedMeshComp )
		{
			AttachedMeshComp.SetCullDistance(CullDistance);
		}
	}
}


static function SetFullAnimWeightEnabled(XComUnitPawn UnitPawn, bool bPhysicsEnabled)
{
	
	local SkeletalMeshComponent SkelMesh;

	SkelMesh = UnitPawn.Mesh;

	if (SkelMesh != None && SkelMesh.PhysicsAssetInstance != None)
	{
		SkelMesh.PhysicsAssetInstance.SetFullAnimWeightBonesFixed(!bPhysicsEnabled, SkelMesh);
	}
}


//static function bool HasSeenAlien(name AlienTemplateName)
//{
//	local X2CharacterTemplate AlienTemplate;
//	local XComGameState_HeadquartersXCom XComHQ;
//
//	XComHQ = XComGameState_HeadquartersXCom(`XCOMHISTORY.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
//	AlienTemplate = class'X2CharacterTemplateManager'.static.GetCharacterTemplateManager().FindCharacterTemplate('Gatekeeper');
//
//	return XComHQ.HasSeenCharacterTemplate(AlienTemplate);
//}
//




static function name BuildLewdLoopAnimNameForTemplateName(name SourceTemplateName, name ParticipantTemplateName, int AnimIndex, int StageIndex)
{
	local string AnimNameStr;
	AnimNameStr = "Lewd_" $ SourceTemplateName $ "_" $ AnimIndex $ "_" $ ParticipantTemplateName $ "_Loop_" $ StageIndex;
	return name(AnimNameStr);	
}



static function LEWDAnimInfo GetLewdAnimInfoForUnit(XComGameState_Unit SourceUnit, int AnimIndex)
{
	return GetLewdAnimInfoForAlienName(SourceUnit.GetMyTemplateName(), AnimIndex);
}


static function name GetLewdAnimLoopNameForUnit(XComGameState_Unit SourceUnit, bool bIsSourceUnit, int AnimIndex, int AnimLoopIndex)
{
	local LEWDAnimInfo AnimInfo;

    AnimInfo = GetLewdAnimInfoForAlienName(SourceUnit.GetMyTemplateName(), AnimIndex);

	// Pick last index if no more loop anims available, assumes SourceLoopAnims and TargetLoopAnims are the same length
	AnimLoopIndex = AnimLoopIndex < AnimInfo.SourceLoopAnims.Length ? AnimLoopIndex : AnimInfo.SourceLoopAnims.Length - 1;
	return  bIsSourceUnit ? AnimInfo.SourceLoopAnims[AnimLoopIndex].LoopAnim : AnimInfo.TargetLoopAnims[AnimLoopIndex].LoopAnim;
}

static function LEWDAnimInfo GetLewdAnimInfoForAlienName(name AlienName, int AnimIndex)
{
	local array<LEWDAnimInfo> PossibleAnimInfos;
	local LEWDAnimInfo BadAnimInfo;
	
	PossibleAnimInfos = GetAllLewdAnimInfosForAlienName(AlienName);
	if(PossibleAnimInfos.Length >= AnimIndex) 
	{
		// If allow multiple in the future need to change this to a random, aswell as modify LewdBoundStatus and other... 
		return PossibleAnimInfos[AnimIndex];
	}
	return BadAnimInfo;
}


static function array<LEWDAnimInfo> GetAllLewdAnimInfosForAlienName(name AlienName)
{
	local array<LEWDAnimInfo> AllAnimInfos;
	local array<LEWDAnimInfo> PossibleAnimInfos;
	local LEWDAnimInfo AnimInfo;

	local int i;

	AllAnimInfos = default.LewdAnims;

	LogActivity("GetAllLewdAnimInfosForAlienName(" $ string(AlienName) $ ")");

	for(i = 0; i < AllAnimInfos.Length; i++)
	{
		AnimInfo = AllAnimInfos[i];
		if(AnimInfo.Alien == AlienName)
		{
			PossibleAnimInfos.AddItem(AnimInfo);
		}
	}
	return PossibleAnimInfos;
}

