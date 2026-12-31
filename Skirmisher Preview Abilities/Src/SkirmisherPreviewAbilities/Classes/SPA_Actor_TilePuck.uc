class SPA_Actor_TilePuck extends X2Actor_InvalidTarget;

const FloorOffset = 7.0;

function PlaceOnTile(TTile Tile, TTile FacingTile, int YawOffsetDegrees)
{
	local XComWorldData World;
	local vector Position;
	local vector Direction;
	local rotator Facing;

	World = `XWORLD;

	if (!World.GetFloorPositionForTile(Tile, Position))
	{
		Position = World.GetPositionFromTileCoordinates(Tile);
	}

	Position.Z += FloorOffset;

	Direction = World.GetPositionFromTileCoordinates(FacingTile) - World.GetPositionFromTileCoordinates(Tile);
	Facing.Yaw = atan2(Direction.Y, Direction.X) * RadToUnrRot + YawOffsetDegrees * 65536 / 360;

	SetLocation(Position);
	SetRotation(Facing);
	SetHidden(false);
}

function UseMesh(string ObjectPath)
{
	local StaticMesh PuckMesh;

	PuckMesh = StaticMesh(`CONTENT.RequestGameArchetype(ObjectPath));

	if (PuckMesh != none)
	{
		StaticMeshComponent.SetStaticMesh(PuckMesh);
	}
}

defaultproperties
{
	Begin Object Name=StaticMeshComponent0
		bTranslucentIgnoreFOW=TRUE
		TranslucencySortPriority=1000
	End Object

	MeshPath="UI_3D.CursorSet.S_MovePuck_Slash"
}
