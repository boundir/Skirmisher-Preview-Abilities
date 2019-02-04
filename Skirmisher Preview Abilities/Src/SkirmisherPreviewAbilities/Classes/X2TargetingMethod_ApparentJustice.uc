class X2TargetingMethod_ApparentJustice extends X2TargetingMethod;

function DirectSetTarget(int TargetIndex)
{
	local XComGameState_Unit SourceUnitState, TargetUnitState;
    local XComGameStateHistory History;
	local XComWorldData World;
	local TTIle TeleportToTile;
	local Vector PreferredDirection;
	local int TargetID;
	local array<TTile> Tiles;

    History = `XCOMHISTORY;
	World = `XWORLD;

	PreferredDirection = Normal(World.GetPositionFromTileCoordinates(TargetUnitState.TileLocation) - World.GetPositionFromTileCoordinates(SourceUnitState.TileLocation));
	
    super.DirectSetTarget(TargetIndex);

	TargetID = GetTargetedObjectID();
	if (TargetID != 0)
	{
		TargetUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TargetID));
		if (TargetUnit != none)
		{
			// Prioritize selecting a tile that we can use the bind ability from.  (visible without peek, not high cover)
			if( HasBindableNeighborTile(SourceUnitState, PreferredDirection, TeleportToTile) 
									// If that fails, select any valid neighbor tile.  Drop the validator.
				|| (!RequireVisibleTile && SourceUnitState.FindAvailableNeighborTileWeighted(PreferredDirection, TeleportToTile)) )
			{
				DrawAOETiles(Tiles);
			}
		}
	}
}

function Update(float DeltaTime)
{
	local XComGameState_Ability ActualAbility;
	local array<Actor> CurrentlyMarkedTargets;
	local vector NewTargetLocation;
	local TTile SnapTile;

	NewTargetLocation = GetTargetedActor().Location;
	SnapTile = `XWORLD.GetTileCoordinatesFromPosition( NewTargetLocation );
	`XWORLD.GetFloorPositionForTile( SnapTile, NewTargetLocation );

	if(NewTargetLocation != CachedTargetLocation)
	{		
		ActualAbility = Ability;
		GetTargetedActors(NewTargetLocation, CurrentlyMarkedTargets);
		CheckForFriendlyUnit(CurrentlyMarkedTargets);	
		MarkTargetedActors(CurrentlyMarkedTargets, (!AbilityIsOffensive) ? FiringUnit.GetTeam() : eTeam_None );

		Ability = ActualAbility;
		CachedTargetLocation = NewTargetLocation;
	}
}

function Canceled()
{
	ClearTargetedActors();
	super.Canceled();
}

static function bool HasBindableNeighborTile(XComGameState_Unit SourceUnitState, vector PreferredDirection=vect(1,0,0), optional out TTile TeleportToTile )
{
	if( SourceUnitState.FindAvailableNeighborTileWeighted(PreferredDirection, TeleportToTile, IsTileValidForBind) )
	{
		return true;
	}
	return false;
}