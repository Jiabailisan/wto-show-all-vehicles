function getFilteredDamageDecals(filterOptions, favorites = null) {
  let result = isDamageDecalsAvailable() ? getFilteredDamageDecalTypes(filterOptions, favorites) : []
  if (favorites != null || filterOptions?.onlyRecieved)
    return result
  foreach (id in catalogIds("damage"))
    if ((!isDamageDecalsAvailable() || getDamageDecalTypeById(id) == null) && matchesMissing(id, filterOptions, "damage"))
      result.append({ decalType = id, wtoMissing = true })
  return result
}

function filterProfileDecals(items, options) {
  let real = items.filter(@(v) !(v?.wtoMissing ?? false))
  let visible = filterDecorators(real, decoratorTypes.DECALS, options)
  return visible.extend(items.filter(@(v) v?.wtoMissing && matchesMissing(v.id, options, "decal")))
}

let missingTile = @(id, kind = "decal") { id, wtoMissing = true, statusLock = null,
  image = "#ui/gameuiskin#locked.svg", tooltipId = null, label = missingLabel(id, kind) }