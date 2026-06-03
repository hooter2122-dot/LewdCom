class X2Ability_DebugEffect extends X2Ability;


static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateApplyNakedEffect());

	return Templates;
}

static function X2AbilityTemplate CreateApplyNakedEffect()
{
	local X2AbilityTemplate Template;	

	`CREATE_X2ABILITY_TEMPLATE(Template, 'ApplyNaked');

	Template.AbilitySourceName = 'eAbilitySource_Standard';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;
	Template.bUseAmmoAsChargesForHUD = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SimpleSingleTarget;
	
	Template.AddTargetEffect(class'X2Effect_Naked'.static.CreateNakedEffect(2, true));

	Template.AbilityTriggers.AddItem(new class'X2AbilityTrigger_Placeholder');

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	Template.BuildVisualizationFn = TypicalAbility_BuildVisualization;

	Template.Hostility = eHostility_Offensive;

 
	return Template;
}


