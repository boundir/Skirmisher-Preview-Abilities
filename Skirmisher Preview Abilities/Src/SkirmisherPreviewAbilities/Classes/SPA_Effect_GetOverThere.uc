class SPA_Effect_GetOverThere extends X2Effect_GetOverThere;

simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComGameState_Unit SourceUnitState;
	local array<TTile> Candidates;
	local TTile ChosenTile;

	if (ApplyEffectParameters.AbilityInputContext.TargetLocations.Length > 0)
	{
		class'SPA_TileHelper'.static.GetWrathCandidates(XComGameState_Unit(kNewTargetState), Candidates);

		if (class'SPA_TileHelper'.static.FindChosenTile(Candidates, ApplyEffectParameters.AbilityInputContext.TargetLocations, ChosenTile))
		{
			SourceUnitState = XComGameState_Unit(NewGameState.GetGameStateForObjectID(ApplyEffectParameters.SourceStateObjectRef.ObjectID));

			if (SourceUnitState == none)
			{
				SourceUnitState = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', ApplyEffectParameters.SourceStateObjectRef.ObjectID));
			}

			class'SPA_TileHelper'.static.MoveUnitToTile(SourceUnitState, ChosenTile, NewGameState);
			return;
		}
	}

	super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);
}
