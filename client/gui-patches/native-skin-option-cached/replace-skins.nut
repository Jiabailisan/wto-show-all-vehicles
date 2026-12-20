  local skins = unit.getSkins()
  if (showDownloadable)
    skins = addDownloadableLiveSkins(skins, unit)
  let cachedForUnit = cachedSkinsForUnit(unit.name)
  let cachedLeaves = {}
  if (cachedForUnit.len() > 0) {
    skins = [].extend(skins)
    let present = {}
    foreach (s in skins)
      present[(s?.name ?? "") == "" ? DEFAULT_SKIN_NAME : s.name] <- true
    foreach (row in cachedForUnit) {
      cachedLeaves[row.leaf] <- true
      if (!(row.leaf in present)) {
        present[row.leaf] <- true
        skins.append({ name = row.leaf, nameLocId = "", descLocId = "", isDownloadable = false, forceVisible = true, wtoCached = true })
      }
    }
  }