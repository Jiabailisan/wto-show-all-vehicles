let getShownDecal = @(p) !p.isDecalShown ? null
  : p.decals.findvalue(@(v) v.decal.id == p.selectedDecal)?.decal
let getShownDamageDecalType = @(p) !p.isDecalShown ? null : getDamageDecalTypeById(p.selectedDecal)
