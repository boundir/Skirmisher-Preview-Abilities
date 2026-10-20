class SPA_Actor_SlashIndicator extends X2Actor_InvalidTarget;

const FloorOffset = 7.0;

function PlaceOn(TTile StruckTile, TTile AttackerTile, int UnitSize)
{
	local XComWorldData World;
	local vector Position;
	local vector ToAttacker;
	local rotator Facing;

	World = `XWORLD;

	if (!World.GetFloorPositionForTile(StruckTile, Position))
	{
		Position = World.GetPositionFromTileCoordinates(StruckTile);
	}

	Position.Z += FloorOffset;

	ToAttacker = World.GetPositionFromTileCoordinates(AttackerTile) - World.GetPositionFromTileCoordinates(StruckTile);
	Facing.Yaw = atan2(ToAttacker.Y, ToAttacker.X) * RadToUnrRot;

	SetLocation(Position);
	SetRotation(Facing);
	SetDrawScale(Max(UnitSize, 1));
	SetHidden(false);
}

defaultproperties
{
	Begin Object Name=StaticMeshComponent0
		bTranslucentIgnoreFOW=TRUE
		TranslucencySortPriority=1000
	End Object

	MeshPath="UI_3D.CursorSet.CoverChargeAndSlash"
}
