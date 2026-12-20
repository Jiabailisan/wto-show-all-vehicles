  let known = {}
  foreach (row in decals)
    known[row.id] <- true
  let groups = extendGroups(getCachedDataByType(decoratorTypes.DECALS), "decal", null, known)
  decals.extend(groups.missing.values())
  return { decals, totalReceived, groups }
