let getShownDecal = @(p) !p.isDecalShown ? null
  : p.decals.findvalue(@(v) v.id == p.selectedDecal)?.decal
let missingSelection = @(p) p.tiles.findvalue(@(t) t.id == p.selectedDecal && t?.wtoMissing)
let getShownDamageDecalType = @(p) !p.isDecalShown || missingSelection(p) != null ? null : getDamageDecalTypeById(p.selectedDecal)
