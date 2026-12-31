class SPA_TargetingMethod_Wrath extends SPA_TargetingMethod_Base;

function name GetMode()
{
	return class'SPA_Settings'.static.GetWrathMode();
}

function bool ShowsSlashIndicator()
{
	return true;
}

function string GetPuckMeshPath()
{
	return class'SPA_Defaults'.default.WrathPuckMesh;
}

function TTile GetPuckFacingTile()
{
	return TargetState.TileLocation;
}

function int GetPuckYawOffset()
{
	return class'SPA_Defaults'.default.WrathPuckYawOffset;
}

function bool ComputeDefaultTile(out TTile Tile)
{
	return class'SPA_TileHelper'.static.GetWrathDefaultTile(UnitState, TargetState, Tile);
}

function ComputeCandidates(out array<TTile> OutCandidates)
{
	class'SPA_TileHelper'.static.GetWrathCandidates(TargetState, OutCandidates);
}
