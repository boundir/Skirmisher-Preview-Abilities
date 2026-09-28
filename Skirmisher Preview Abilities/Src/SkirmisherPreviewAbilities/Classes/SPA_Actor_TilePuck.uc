class SPA_Actor_TilePuck extends X2Actor_InvalidTarget;

function PlaceOnTile(TTile Tile)
{
	local XComWorldData World;
	local vector Position;

	World = `XWORLD;

	if (!World.GetFloorPositionForTile(Tile, Position))
	{
		Position = World.GetPositionFromTileCoordinates(Tile);
	}

	SetLocation(Position);
	SetHidden(false);
}

defaultproperties
{
	Begin Object Name=StaticMeshComponent0
		bTranslucentIgnoreFOW=TRUE
		TranslucencySortPriority=1000
	End Object

	MeshPath="UI_3D.CursorSet.S_MovePuck"
}
