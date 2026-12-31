class SPA_TargetingMethod_Justice extends SPA_TargetingMethod_Base;

function name GetMode()
{
	return class'SPA_Settings'.static.GetJusticeMode();
}

function string GetPuckMeshPath()
{
	return class'SPA_Defaults'.default.JusticePuckMesh;
}

function TTile GetPuckFacingTile()
{
	return UnitState.TileLocation;
}

function int GetPuckYawOffset()
{
	return class'SPA_Defaults'.default.JusticePuckYawOffset;
}

function bool ComputeDefaultTile(out TTile Tile)
{
	return class'SPA_TileHelper'.static.GetJusticeDefaultTile(UnitState, TargetState, Tile);
}

function ComputeCandidates(out array<TTile> OutCandidates)
{
	class'SPA_TileHelper'.static.GetJusticeCandidates(UnitState, OutCandidates);
}
