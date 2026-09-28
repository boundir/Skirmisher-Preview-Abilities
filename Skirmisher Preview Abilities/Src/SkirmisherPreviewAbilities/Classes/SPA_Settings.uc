class SPA_Settings extends Object config(SkirmisherPreviewAbilities_NullConfig);

var config int ConfigVersion;
var config name JusticeMode;
var config name WrathMode;

static function bool HasSavedSettings()
{
	return default.ConfigVersion >= class'SPA_Defaults'.default.Version;
}

static function name GetJusticeMode()
{
	return NormalizeMode(HasSavedSettings() ? default.JusticeMode : class'SPA_Defaults'.default.JusticeMode);
}

static function name GetWrathMode()
{
	return NormalizeMode(HasSavedSettings() ? default.WrathMode : class'SPA_Defaults'.default.WrathMode);
}

static function SaveModes(name NewJusticeMode, name NewWrathMode)
{
	default.JusticeMode = NormalizeMode(NewJusticeMode);
	default.WrathMode = NormalizeMode(NewWrathMode);
	default.ConfigVersion = class'SPA_Defaults'.default.Version;
	StaticSaveConfig();
}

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
