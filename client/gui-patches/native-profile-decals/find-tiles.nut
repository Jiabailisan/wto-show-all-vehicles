  if (categoryId == DAMAGE_DECALS_CATEGORY_ID)
    return getFilteredDamageDecals(filterOptions).map(@(t) getDamageDecalTileView(t))
