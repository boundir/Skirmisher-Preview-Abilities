class SPA_Settings extends Object config(SkirmisherPreviewAbilities);

var config name JusticeMode;
var config name WrathMode;

static function name NormalizeMode(name Mode)
{
	if (Mode == 'Off' || Mode == 'Preview' || Mode == 'Choose')
	{
		return Mode;
	}

	return 'Preview';
}

static function bool IsPreviewEnabled(name Mode)
{
	return NormalizeMode(Mode) != 'Off';
}

static function bool IsChoiceEnabled(name Mode)
{
	return NormalizeMode(Mode) == 'Choose';
}
