class SPA_TemplateAccess extends X2AbilityTemplate;

static function bool ReplaceTargetEffect(X2AbilityTemplate Template, int Index, X2Effect Effect)
{
	if (Template == none || Effect == none || Index < 0 || Index >= Template.AbilityTargetEffects.Length)
	{
		return false;
	}

	Template.AbilityTargetEffects[Index] = Effect;

	return true;
}
