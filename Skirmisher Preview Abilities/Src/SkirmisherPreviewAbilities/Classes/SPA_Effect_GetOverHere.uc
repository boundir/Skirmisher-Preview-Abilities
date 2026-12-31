class SPA_Effect_GetOverHere extends X2Effect_GetOverHere;

simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComGameState_Unit SourceUnitState;
	local array<TTile> Candidates;
	local TTile ChosenTile;

	if (ApplyEffectParameters.AbilityInputContext.TargetLocations.Length > 0)
	{
		SourceUnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(ApplyEffectParameters.SourceStateObjectRef.ObjectID));
		class'SPA_TileHelper'.static.GetJusticeCandidates(SourceUnitState, Candidates);

		if (class'SPA_TileHelper'.static.FindChosenTile(Candidates, ApplyEffectParameters.AbilityInputContext.TargetLocations, ChosenTile))
		{
			class'SPA_TileHelper'.static.MoveUnitToTile(XComGameState_Unit(kNewTargetState), ChosenTile, NewGameState);
			return;
		}
	}

	super.OnEffectAdded(ApplyEffectParameters, kNewTargetState, NewGameState, NewEffectState);
}
