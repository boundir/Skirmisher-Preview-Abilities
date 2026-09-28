class SPA_MCMListener extends UIScreenListener;

`include(SkirmisherPreviewAbilities/Src/ModConfigMenuAPI/MCM_API_Includes.uci)

var localized string PageTitle;
var localized string GroupLabel;
var localized string JusticeLabel;
var localized string JusticeTooltip;
var localized string WrathLabel;
var localized string WrathTooltip;
var localized string ModeOff;
var localized string ModePreview;
var localized string ModeChoose;

var name PendingJusticeMode;
var name PendingWrathMode;

event OnInit(UIScreen Screen)
{
	`MCM_API_Register(Screen, BuildPage);
}

simulated function BuildPage(MCM_API_Instance ConfigAPI, int GameMode)
{
	local MCM_API_SettingsPage Page;
	local MCM_API_SettingsGroup Group;
	local array<string> ModeLabels;

	PendingJusticeMode = class'SPA_Settings'.static.GetJusticeMode();
	PendingWrathMode = class'SPA_Settings'.static.GetWrathMode();

	ModeLabels.AddItem(default.ModeOff);
	ModeLabels.AddItem(default.ModePreview);
	ModeLabels.AddItem(default.ModeChoose);

	Page = ConfigAPI.NewSettingsPage(default.PageTitle);
	Page.SetPageTitle(default.PageTitle);
	Page.SetSaveHandler(OnSave);

	Group = Page.AddGroup('SPA_Modes', default.GroupLabel);
	Group.AddDropdown('JusticeMode', default.JusticeLabel, default.JusticeTooltip, ModeLabels, ModeToLabel(PendingJusticeMode), SaveJusticeMode);
	Group.AddDropdown('WrathMode', default.WrathLabel, default.WrathTooltip, ModeLabels, ModeToLabel(PendingWrathMode), SaveWrathMode);

	Page.ShowSettings();
}

simulated function string ModeToLabel(name Mode)
{
	switch (class'SPA_Settings'.static.NormalizeMode(Mode))
	{
		case 'Off':
			return default.ModeOff;
		case 'Choose':
			return default.ModeChoose;
		default:
			return default.ModePreview;
	}
}

simulated function name LabelToMode(string Label)
{
	if (Label == default.ModeOff)
	{
		return 'Off';
	}

	if (Label == default.ModeChoose)
	{
		return 'Choose';
	}

	return 'Preview';
}

simulated function SaveJusticeMode(MCM_API_Setting Setting, string Value)
{
	PendingJusticeMode = LabelToMode(Value);
}

simulated function SaveWrathMode(MCM_API_Setting Setting, string Value)
{
	PendingWrathMode = LabelToMode(Value);
}

simulated function OnSave(MCM_API_SettingsPage Page)
{
	class'SPA_Settings'.static.SaveModes(PendingJusticeMode, PendingWrathMode);
	`log("Saved JusticeMode=" $ PendingJusticeMode $ " WrathMode=" $ PendingWrathMode $ " ConfigVersion=" $ class'SPA_Settings'.default.ConfigVersion,, 'SkirmisherPreviewAbilities');
}

defaultproperties
{
	ScreenClass = none;
}
