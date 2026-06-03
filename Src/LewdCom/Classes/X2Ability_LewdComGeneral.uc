class X2Ability_LewdComGeneral extends X2Ability config(GameData_SoldierSkills);

var name PostLewdName;
var config int PostLewdUnconsciousChance;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreatePostLewdAbility());

	return Templates;
}

// Called from LewdBoundStatus when the bind victim's effect ends (reliable path).
static function ApplyPostLewdUnconscious(
	XComGameState_Unit TargetUnit,
	const out EffectAppliedData ApplyEffectParameters,
	XComGameState NewGameState)
{
	local X2Effect_Persistent StatusEffect;
	local EffectAppliedData NewApplyData;
	local int Roll;

	if (TargetUnit == none || !TargetUnit.IsAlive())
		return;

	if (TargetUnit.IsUnitAffectedByEffectName('Unconscious'))
		return;

	Roll = `SYNC_RAND_STATIC(100);
	if (Roll >= default.PostLewdUnconsciousChance)
		return;

	StatusEffect = class'X2StatusEffects'.static.CreateUnconsciousStatusEffect();
	StatusEffect.DuplicateResponse = eDupe_Ignore;

	NewApplyData.SourceStateObjectRef = ApplyEffectParameters.SourceStateObjectRef;
	NewApplyData.TargetStateObjectRef = ApplyEffectParameters.TargetStateObjectRef;
	NewApplyData.PlayerStateObjectRef = ApplyEffectParameters.PlayerStateObjectRef;

	StatusEffect.ApplyEffect(NewApplyData, TargetUnit, NewGameState);
}

// Hidden template kept on soldiers; unconscious is applied via ApplyPostLewdUnconscious from LewdBoundStatus.
static function X2AbilityTemplate CreatePostLewdAbility()
{
	local X2AbilityTemplate              Template;
	local X2AbilityCost_ActionPoints     ActionPointCost;

	`CREATE_X2ABILITY_TEMPLATE(Template, default.PostLewdName);

	ActionPointCost = new class'X2AbilityCost_ActionPoints';
	ActionPointCost.bFreeCost = true;
	Template.AbilityCosts.AddItem(ActionPointCost);

	Template.AbilityToHitCalc = class'X2Ability'.default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDontDisplayInAbilitySummary = true;

	return Template;
}

defaultproperties
{
	PostLewdName="PostLewd"
	PostLewdUnconsciousChance=10
}
