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
	return HasSavedSettings() ? default.JusticeMode : class'SPA_Defaults'.default.JusticeMode;
}

static function name GetWrathMode()
{
	return HasSavedSettings() ? default.WrathMode : class'SPA_Defaults'.default.WrathMode;
}

static function SaveModes(name NewJusticeMode, name NewWrathMode)
{
	default.JusticeMode = NewJusticeMode;
	default.WrathMode = NewWrathMode;
	default.ConfigVersion = class'SPA_Defaults'.default.Version;
	StaticSaveConfig();
}
