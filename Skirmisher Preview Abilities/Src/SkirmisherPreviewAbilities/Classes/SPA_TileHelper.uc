class SPA_TileHelper extends Object;

static function bool GetJusticeDefaultTile(XComGameState_Unit Shooter, XComGameState_Unit Target, out TTile DefaultTile)
{
	local XComWorldData World;
	local vector PreferredDirection;

	World = `XWORLD;
	PreferredDirection = Normal(World.GetPositionFromTileCoordinates(Target.TileLocation) - World.GetPositionFromTileCoordinates(Shooter.TileLocation));

	return class'X2Effect_GetOverHere'.static.HasBindableNeighborTile(Shooter, PreferredDirection, DefaultTile);
}

static function bool GetWrathDefaultTile(XComGameState_Unit Shooter, XComGameState_Unit Target, out TTile DefaultTile)
{
	local XComWorldData World;
	local vector PreferredDirection;
	local X2Condition_Wrath WrathCondition;

	World = `XWORLD;
	PreferredDirection = Normal(World.GetPositionFromTileCoordinates(Shooter.TileLocation) - World.GetPositionFromTileCoordinates(Target.TileLocation));

	WrathCondition = new class'X2Condition_Wrath';
	WrathCondition.TargetTile = Target.TileLocation;

	return Target.FindAvailableNeighborTileWeighted(PreferredDirection, DefaultTile, class'X2Condition_Wrath'.static.DefaultMeleeVisibility, WrathCondition);
}

static function GetJusticeCandidates(XComGameState_Unit Shooter, out array<TTile> Candidates)
{
	CollectNeighborTiles(Shooter, false, Candidates);
}

static function GetWrathCandidates(XComGameState_Unit Target, out array<TTile> Candidates)
{
	CollectNeighborTiles(Target, true, Candidates);
}

static function bool ContainsTile(const out array<TTile> Tiles, const out TTile Tile)
{
	local TTile Candidate;

	foreach Tiles(Candidate)
	{
		if (Candidate == Tile)
		{
			return true;
		}
	}

	return false;
}

static function bool FindChosenTile(const out array<TTile> Candidates, array<vector> TargetLocations, out TTile ChosenTile)
{
	local XComWorldData World;
	local TTile Tile;
	local int Index;

	World = `XWORLD;

	for (Index = TargetLocations.Length - 1; Index >= 0; --Index)
	{
		Tile = World.GetTileCoordinatesFromPosition(TargetLocations[Index]);

		if (ContainsTile(Candidates, Tile))
		{
			ChosenTile = Tile;
			return true;
		}
	}

	return false;
}

static function MoveUnitToTile(XComGameState_Unit MovedUnit, TTile Tile, XComGameState NewGameState)
{
	local X2EventManager EventManager;

	EventManager = `XEVENTMGR;

	MovedUnit.SetVisibilityLocation(Tile);
	EventManager.TriggerEvent('ObjectMoved', MovedUnit, MovedUnit, NewGameState);
	EventManager.TriggerEvent('UnitMoveFinished', MovedUnit, MovedUnit, NewGameState);
}

static function CollectNeighborTiles(XComGameState_Unit Anchor, bool UseWrathRule, out array<TTile> Candidates)
{
	local XComWorldData World;
	local X2Condition_Wrath WrathCondition;
	local Object NoObject;
	local TTile AnchorTile;
	local TTile NeighborTile;
	local array<Actor> TileActors;
	local bool IsValid;

	World = `XWORLD;
	AnchorTile = Anchor.TileLocation;
	Candidates.Length = 0;

	if (UseWrathRule)
	{
		WrathCondition = new class'X2Condition_Wrath';
		WrathCondition.TargetTile = AnchorTile;
	}

	NeighborTile = AnchorTile;

	for (NeighborTile.X = AnchorTile.X - 1; NeighborTile.X <= AnchorTile.X + 1; ++NeighborTile.X)
	{
		for (NeighborTile.Y = AnchorTile.Y - 1; NeighborTile.Y <= AnchorTile.Y + 1; ++NeighborTile.Y)
		{
			TileActors = World.GetActorsOnTile(NeighborTile);

			if (TileActors.Length != 0 || World.GetFloorTileZ(NeighborTile, false) != AnchorTile.Z)
			{
				continue;
			}

			if (UseWrathRule)
			{
				IsValid = class'X2Condition_Wrath'.static.DefaultMeleeVisibility(NeighborTile, AnchorTile, WrathCondition);
			}
			else
			{
				IsValid = class'X2Effect_GetOverHere'.static.IsTileValidForBind(NeighborTile, AnchorTile, NoObject);
			}

			if (IsValid)
			{
				Candidates.AddItem(NeighborTile);
			}
		}
	}
}
