class SPA_Effect_GetOverHere extends X2Effect_GetOverHere;

simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComGameStateHistory History;
	local XComGameState_Unit SourceUnitState;
	local XComGameState_Unit TargetUnitState;
	local array<TTile> Candidates;
	local TTile ChosenTile;

	History = `XCOMHISTORY;
	SourceUnitState = XComGameState_Unit(History.GetGameStateForObjectID(ApplyEffectParameters.SourceStateObjectRef.ObjectID));
	TargetUnitState = XComGameState_Unit(kNewTargetState);

	if (SourceUnitState != none && TargetUnitState != none && ApplyEffectParameters.AbilityInputContext.TargetLocations.Length > 0)
	{
		class'SPA_TileHelper'.static.GetJusticeCandidates(SourceUnitState, Candidates);

		if (class'SPA_TileHelper'.static.FindChosenTile(Candidates, ApplyEffectParameters.AbilityInputContext.TargetLocations, ChosenTile))
		{
			class'SPA_TileHelper'.static.MoveUnitToTile(TargetUnitState, ChosenTile, NewGameState);
			return;
		}
	}

	super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);
}
