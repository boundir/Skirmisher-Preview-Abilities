class X2DLCInfo_SkirmisherPreviewAbilities extends X2DownloadableContentInfo;

static event OnPostTemplatesCreated()
{
	PatchJustice();
	PatchWrath();
}

static function PatchJustice()
{
	local X2AbilityTemplate Template;
	local X2Effect_GetOverHere VanillaEffect;
	local SPA_Effect_GetOverHere NewEffect;
	local int Index;

	Template = FindTemplate('Justice');

	if (Template == none)
	{
		return;
	}

	Template.TargetingMethod = class'SPA_TargetingMethod_Justice';

	Index = FindTargetEffectIndex(Template, class'X2Effect_GetOverHere');

	if (Index < 0)
	{
		return;
	}

	VanillaEffect = X2Effect_GetOverHere(Template.AbilityTargetEffects[Index]);
	NewEffect = new class'SPA_Effect_GetOverHere';
	CopyEffectFields(VanillaEffect, NewEffect);
	NewEffect.OverrideStartAnimName = VanillaEffect.OverrideStartAnimName;
	NewEffect.OverrideStopAnimName = VanillaEffect.OverrideStopAnimName;
	NewEffect.RequireVisibleTile = VanillaEffect.RequireVisibleTile;

	class'SPA_TemplateAccess'.static.ReplaceTargetEffect(Template, Index, NewEffect);
}

static function PatchWrath()
{
	local X2AbilityTemplate Template;
	local X2Effect_GetOverThere VanillaEffect;
	local SPA_Effect_GetOverThere NewEffect;
	local int Index;

	Template = FindTemplate('SkirmisherVengeance');

	if (Template == none)
	{
		return;
	}

	Template.TargetingMethod = class'SPA_TargetingMethod_Wrath';

	Index = FindTargetEffectIndex(Template, class'X2Effect_GetOverThere');

	if (Index < 0)
	{
		return;
	}

	VanillaEffect = X2Effect_GetOverThere(Template.AbilityTargetEffects[Index]);
	NewEffect = new class'SPA_Effect_GetOverThere';
	CopyEffectFields(VanillaEffect, NewEffect);

	class'SPA_TemplateAccess'.static.ReplaceTargetEffect(Template, Index, NewEffect);
}

static function X2AbilityTemplate FindTemplate(name TemplateName)
{
	local X2AbilityTemplate Template;

	Template = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager().FindAbilityTemplate(TemplateName);

	if (Template == none)
	{
		`log("Ability template" @ TemplateName @ "not found, nothing patched",, 'SkirmisherPreviewAbilities');
	}

	return Template;
}

static function int FindTargetEffectIndex(X2AbilityTemplate Template, class<X2Effect> EffectClass)
{
	local int Index;

	for (Index = 0; Index < Template.AbilityTargetEffects.Length; ++Index)
	{
		if (Template.AbilityTargetEffects[Index].Class == EffectClass)
		{
			return Index;
		}
	}

	`log("No" @ EffectClass @ "target effect on" @ Template.DataName $ ", tile choice disabled for it",, 'SkirmisherPreviewAbilities');

	return -1;
}

static function CopyEffectFields(X2Effect From, X2Effect To)
{
	To.TargetConditions = From.TargetConditions;
	To.bApplyOnHit = From.bApplyOnHit;
	To.bApplyOnMiss = From.bApplyOnMiss;
	To.bApplyToWorldOnHit = From.bApplyToWorldOnHit;
	To.bApplyToWorldOnMiss = From.bApplyToWorldOnMiss;
	To.bUseSourcePlayerState = From.bUseSourcePlayerState;
	To.ApplyChance = From.ApplyChance;
	To.ApplyChanceFn = From.ApplyChanceFn;
	To.MinStatContestResult = From.MinStatContestResult;
	To.MaxStatContestResult = From.MaxStatContestResult;
	To.MultiTargetStatContestInfo = From.MultiTargetStatContestInfo;
	To.DamageTypes = From.DamageTypes;
	To.bIsImpairing = From.bIsImpairing;
	To.bIsImpairingMomentarily = From.bIsImpairingMomentarily;
	To.bBringRemoveVisualizationForward = From.bBringRemoveVisualizationForward;
	To.bShowImmunity = From.bShowImmunity;
	To.bShowImmunityAnyFailure = From.bShowImmunityAnyFailure;
	To.DelayVisualizationSec = From.DelayVisualizationSec;
	To.bAppliesDamage = From.bAppliesDamage;
	To.bCanBeRedirected = From.bCanBeRedirected;
	To.OverrideMissMessage = From.OverrideMissMessage;
	To.bHideDeathWorldMessage = From.bHideDeathWorldMessage;
}
