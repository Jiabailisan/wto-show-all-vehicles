  if (categoryId == DAMAGE_DECALS_CATEGORY_ID)
    return getFilteredDamageDecals(filterOptions).map(@(t) t?.wtoMissing
      ? missingTile(t.decalType, "damage") : getDamageDecalTileView(t))