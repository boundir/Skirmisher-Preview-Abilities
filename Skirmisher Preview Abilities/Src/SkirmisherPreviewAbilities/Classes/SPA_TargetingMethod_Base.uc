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
	ReadSettings();

	// Spawned before super.Init because X2TargetingMethod_TopDown.Init already targets the first enemy.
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

	`log("Targeting" @ Ability.GetMyTemplateName() @ "preview" @ PreviewEnabled @ "choice" @ ChoiceEnabled @ "puck" @ Puck @ "show icon" @ class'SPA_Defaults'.default.ShowAbilityIcon @ "mesh override '" $ GetPuckMeshPath() $ "'",, 'SkirmisherPreviewAbilities');

	// Ability is only known after super.Init.
	if (Puck != none && GetPuckMeshPath() == "" && class'SPA_Defaults'.default.ShowAbilityIcon)
	{
		Puck.UseAbilityIcon(Ability.GetMyTemplate().IconImage);
	}

	if (ChoiceEnabled)
	{
		AOEMeshActor.InstancedMeshComponent.bTranslucentIgnoreFOW = true;
		AOEMeshActor.InstancedMeshComponent.SetStaticMesh(StaticMesh(DynamicLoadObject("UI_3D.Tile.AOETile_Neutral", class'StaticMesh')));
	}

	RefreshVisuals();
}

function DirectSetTarget(int TargetIndex)
{
	local XComGameStateHistory History;

	super.DirectSetTarget(TargetIndex);

	History = `XCOMHISTORY;
	TargetState = XComGameState_Unit(History.GetGameStateForObjectID(GetTargetedObjectID()));

	Candidates.Length = 0;
	HasDefaultTile = false;

	if (TargetState != none && UnitState != none)
	{
		HasDefaultTile = ComputeDefaultTile(UnitState, TargetState, DefaultTile);

		if (ChoiceEnabled)
		{
			ComputeCandidates(UnitState, TargetState, Candidates);
		}
	}

	SelectedTile = DefaultTile;
	RefreshVisuals();
	UpdateFramingCamera();
}

// Frames the shooter, the target and the landing tiles together.
function UpdateFramingCamera()
{
	local XComWorldData World;
	local Actor TargetActor;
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
		if (Candidates.Length > 0)
		{
			foreach Candidates(Tile)
			{
				TilePosition = World.GetPositionFromTileCoordinates(Tile);

				if (World.Volume.EncompassesPoint(TilePosition))
				{
					FramingCamera.AddFocusPoint(TilePosition, true);
				}
			}
		}
		else
		{
			TilePosition = World.GetPositionFromTileCoordinates(DefaultTile);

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

function TTile GetPuckFacingTile()
{
	return UnitState.TileLocation;
}

function int GetPuckYawOffset()
{
	return class'SPA_Defaults'.default.JusticePuckYawOffset;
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

	return class'SPA_TileHelper'.static.ContainsTile(Candidates, CursorTile);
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

function ReadSettings();

function bool ShowsSlashIndicator()
{
	return false;
}

function string GetPuckMeshPath()
{
	return "";
}

function bool ComputeDefaultTile(XComGameState_Unit Shooter, XComGameState_Unit Target, out TTile Tile)
{
	return false;
}

function ComputeCandidates(XComGameState_Unit Shooter, XComGameState_Unit Target, out array<TTile> OutCandidates);
