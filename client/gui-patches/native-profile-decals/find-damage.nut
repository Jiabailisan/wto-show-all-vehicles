function getFilteredDamageDecals(filterOptions, favorites = null) {
  if (!isDamageDecalsAvailable())
    return []
  return getFilteredDamageDecalTypes(filterOptions, favorites)
}
