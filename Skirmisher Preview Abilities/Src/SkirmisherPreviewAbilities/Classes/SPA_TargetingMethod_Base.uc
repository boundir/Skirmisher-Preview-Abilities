class SPA_TargetingMethod_Base extends X2TargetingMethod_TopDown abstract;

var protected SPA_Actor_TilePuck Puck;
var protected bool PreviewEnabled;
var protected bool ChoiceEnabled;
var protected bool HasDefaultTile;
var protected TTile DefaultTile;
var protected TTile SelectedTile;
var protected array<TTile> Candidates;
var protected XComGameState_Unit TargetState;
var protected X2Camera_Midpoint FramingCamera;
var protected SPA_Actor_SlashIndicator SlashIndicator;

function Init(AvailableAction InAction, int NewTargetIndex)
{
	PreviewEnabled = GetMode() != 'Off';
	ChoiceEnabled = GetMode() == 'Choose';

	if (PreviewEnabled)
	{
		Puck = `BATTLE.Spawn(class'SPA_Actor_TilePuck');
		Puck.SetHidden(true);
		Puck.UseMesh(GetPuckMeshPath());

		if (ShowsSlashIndicator())
		{
			SlashIndicator = `BATTLE.Spawn(class'SPA_Actor_SlashIndicator');
			SlashIndicator.SetHidden(true);
		}
	}

	super.Init(InAction, NewTargetIndex);

	if (ChoiceEnabled)
	{
		AOEMeshActor.InstancedMeshComponent.bTranslucentIgnoreFOW = true;
		AOEMeshActor.InstancedMeshComponent.SetStaticMesh(StaticMesh(DynamicLoadObject("UI_3D.Tile.AOETile_Neutral", class'StaticMesh')));
	}

	RefreshVisuals();
}

function DirectSetTarget(int TargetIndex)
{
	super.DirectSetTarget(TargetIndex);

	TargetState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(GetTargetedObjectID()));

	Candidates.Length = 0;
	HasDefaultTile = false;

	if (TargetState != none)
	{
		HasDefaultTile = ComputeDefaultTile(DefaultTile);

		if (ChoiceEnabled)
		{
			ComputeCandidates(Candidates);
		}
	}

	SelectedTile = DefaultTile;
	RefreshVisuals();
	UpdateFramingCamera();
}

function UpdateFramingCamera()
{
	local XComWorldData World;
	local Actor TargetActor;
	local array<TTile> LandingTiles;
	local TTile Tile;
	local vector TilePosition;

	if (!PreviewEnabled || FiringUnit == none)
	{
		return;
	}

	if (FramingCamera != none)
	{
		`CAMERASTACK.RemoveCamera(FramingCamera);
		FramingCamera = none;
	}

	World = `XWORLD;
	TargetActor = GetTargetedActor();

	FramingCamera = new class'X2Camera_Midpoint';
	FramingCamera.Priority = eCameraPriority_GameActions;
	FramingCamera.AddFocusActor(FiringUnit);

	if (TargetActor != none)
	{
		FramingCamera.TargetActor = TargetActor;
		FramingCamera.AddFocusActor(TargetActor);
	}

	if (HasDefaultTile)
	{
		LandingTiles = Candidates;

		if (LandingTiles.Length == 0)
		{
			LandingTiles.AddItem(DefaultTile);
		}

		foreach LandingTiles(Tile)
		{
			TilePosition = World.GetPositionFromTileCoordinates(Tile);

			if (World.Volume.EncompassesPoint(TilePosition))
			{
				FramingCamera.AddFocusPoint(TilePosition, true);
			}
		}
	}

	FramingCamera.RecomputeLookatPointAndZoom(false);
	`CAMERASTACK.AddCamera(FramingCamera);
}

function RefreshVisuals()
{
	if (HasDefaultTile)
	{
		PlaceMarkers();
	}
	else
	{
		HideMarkers();
	}

	if (ChoiceEnabled && Candidates.Length > 0)
	{
		DrawAOETiles(Candidates);
	}
}

function Update(float DeltaTime)
{
	local TTile CursorTile;

	super.Update(DeltaTime);

	if (!ChoiceEnabled || !HasDefaultTile)
	{
		return;
	}

	if (GetCursorCandidate(CursorTile) && CursorTile != SelectedTile)
	{
		SelectedTile = CursorTile;
		PlaceMarkers();
	}
}

function PlaceMarkers()
{
	if (Puck != none)
	{
		Puck.PlaceOnTile(SelectedTile, GetPuckFacingTile(), GetPuckYawOffset());
	}

	if (SlashIndicator != none && TargetState != none)
	{
		SlashIndicator.PlaceOn(TargetState.TileLocation, SelectedTile, TargetState.UnitSize);
	}
}

function HideMarkers()
{
	if (Puck != none)
	{
		Puck.SetHidden(true);
	}

	if (SlashIndicator != none)
	{
		SlashIndicator.SetHidden(true);
	}
}

function bool GetCursorCandidate(out TTile CursorTile)
{
	local XComWorldData World;
	local vector CursorLocation;

	World = `XWORLD;
	CursorLocation = `CURSOR.GetCursorFeetLocation();
	CursorTile = World.GetTileCoordinatesFromPosition(CursorLocation);

	return class'Helpers'.static.FindTileInList(CursorTile, Candidates) != INDEX_NONE;
}

function bool AllowMouseConfirm()
{
	local TTile CursorTile;

	if (ChoiceEnabled && HasDefaultTile && GetCursorCandidate(CursorTile))
	{
		SelectedTile = CursorTile;
		return true;
	}

	return super.AllowMouseConfirm();
}

function GetTargetLocations(out array<Vector> TargetLocations)
{
	local XGUnit TargetVisualizer;
	local XComWorldData World;

	TargetLocations.Length = 0;

	if (!ChoiceEnabled || !HasDefaultTile || SelectedTile == DefaultTile)
	{
		return;
	}

	TargetVisualizer = XGUnit(GetTargetedActor());

	if (TargetVisualizer == none)
	{
		return;
	}

	World = `XWORLD;
	TargetLocations.AddItem(TargetVisualizer.GetShootAtLocation(eHit_Success, UnitState.GetReference()));
	TargetLocations.AddItem(World.GetPositionFromTileCoordinates(SelectedTile));
}

function Canceled()
{
	if (FramingCamera != none)
	{
		`CAMERASTACK.RemoveCamera(FramingCamera);
		FramingCamera = none;
	}

	if (Puck != none)
	{
		Puck.Destroy();
		Puck = none;
	}

	if (SlashIndicator != none)
	{
		SlashIndicator.Destroy();
		SlashIndicator = none;
	}

	super.Canceled();
}

function bool ShowsSlashIndicator()
{
	return false;
}

function name GetMode();

function string GetPuckMeshPath();

function TTile GetPuckFacingTile();

function int GetPuckYawOffset();

function bool ComputeDefaultTile(out TTile Tile);

function ComputeCandidates(out array<TTile> OutCandidates);
