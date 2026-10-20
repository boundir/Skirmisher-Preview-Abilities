class SPA_Actor_TilePuck extends X2Actor_InvalidTarget;

const FloorOffset = 7.0;

const PuckTextureParameter = 'Diffuse';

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

// Replaces the puck mesh with one from the mod's content.
function bool UseMesh(string ObjectPath)
{
	local StaticMesh PuckMesh;

	if (ObjectPath == "")
	{
		return false;
	}

	PuckMesh = StaticMesh(`CONTENT.RequestGameArchetype(ObjectPath));

	if (PuckMesh == none)
	{
		`log("Puck mesh" @ ObjectPath @ "not found through the content manager, keeping the melee puck",, 'SkirmisherPreviewAbilities');
		return false;
	}

	StaticMeshComponent.SetStaticMesh(PuckMesh);

	return true;
}

// Swaps the slash symbol for an ability icon.
function UseAbilityIcon(string IconImage)
{
	local string TexturePath;
	local Texture2D IconTexture;
	local MaterialInstanceConstant PuckMaterial;

	TexturePath = Repl(IconImage, class'UIUtilities_Image'.const.DynamicImagePrefix, "");

	if (TexturePath == "")
	{
		return;
	}

	IconTexture = Texture2D(DynamicLoadObject(TexturePath, class'Texture2D'));

	if (IconTexture == none)
	{
		`log("Icon texture" @ TexturePath @ "not found, keeping the slash puck",, 'SkirmisherPreviewAbilities');
		return;
	}

	`log("Icon texture" @ TexturePath @ "loaded," @ IconTexture.SizeX $ "x" $ IconTexture.SizeY $ ", format" @ IconTexture.Format @ ", puck material before swap" @ StaticMeshComponent.GetMaterial(0),, 'SkirmisherPreviewAbilities');

	PuckMaterial = StaticMeshComponent.CreateAndSetMaterialInstanceConstant(0);
	PuckMaterial.SetTextureParameterValue(PuckTextureParameter, IconTexture);

	`log("Puck material instance" @ PuckMaterial @ "parent" @ PuckMaterial.Parent @ "mesh" @ StaticMeshComponent.StaticMesh,, 'SkirmisherPreviewAbilities');
}

defaultproperties
{
	Begin Object Name=StaticMeshComponent0
		bTranslucentIgnoreFOW=TRUE
		TranslucencySortPriority=1000
	End Object

	MeshPath="UI_3D.CursorSet.S_MovePuck_Slash"
}
