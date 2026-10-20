class SPA_TargetingMethod_Justice extends SPA_TargetingMethod_Base;

function ReadSettings()
{
	PreviewEnabled = class'SPA_Settings'.static.IsPreviewEnabled(class'SPA_Settings'.static.GetJusticeMode());
	ChoiceEnabled = class'SPA_Settings'.static.IsChoiceEnabled(class'SPA_Settings'.static.GetJusticeMode());
}

function string GetPuckMeshPath()
{
	return class'SPA_Defaults'.default.JusticePuckMesh;
}

function bool ComputeDefaultTile(XComGameState_Unit Shooter, XComGameState_Unit Target, out TTile Tile)
{
	return class'SPA_TileHelper'.static.GetJusticeDefaultTile(Shooter, Target, Tile);
}

function ComputeCandidates(XComGameState_Unit Shooter, XComGameState_Unit Target, out array<TTile> OutCandidates)
{
	class'SPA_TileHelper'.static.GetJusticeCandidates(Shooter, OutCandidates);
}
