class SPA_TargetingMethod_Wrath extends SPA_TargetingMethod_Base;

function ReadSettings()
{
	PreviewEnabled = class'SPA_Settings'.static.IsPreviewEnabled(class'SPA_Settings'.static.GetWrathMode());
	ChoiceEnabled = class'SPA_Settings'.static.IsChoiceEnabled(class'SPA_Settings'.static.GetWrathMode());
}

function bool ShowsSlashIndicator()
{
	return true;
}

function TTile GetPuckFacingTile()
{
	return TargetState.TileLocation;
}

function int GetPuckYawOffset()
{
	return class'SPA_Defaults'.default.WrathPuckYawOffset;
}

function string GetPuckMeshPath()
{
	return class'SPA_Defaults'.default.WrathPuckMesh;
}

function bool ComputeDefaultTile(XComGameState_Unit Shooter, XComGameState_Unit Target, out TTile Tile)
{
	return class'SPA_TileHelper'.static.GetWrathDefaultTile(Shooter, Target, Tile);
}

function ComputeCandidates(XComGameState_Unit Shooter, XComGameState_Unit Target, out array<TTile> OutCandidates)
{
	class'SPA_TileHelper'.static.GetWrathCandidates(Target, OutCandidates);
}
