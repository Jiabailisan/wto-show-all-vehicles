  // Visibility alone does not grant ownership. Only stock free headers bypass the unlock check.
  let freeHeaders = [
    "profile_header_default",
    "profile_header_air_burst_01",
    "profile_header_forest_01",
    "profile_header_mountain_01",
    "profile_header_mountain_02",
    "profile_header_scorched_earth_01",
    "profile_header_sea_waves_01",
    "profile_header_sea_waves_02"
  ]
  profileHeaderBackgrounds = getUnlocksByTypeInBlkOrder("background")
    .filter(@(unlock) (unlock?.id ?? "") != "")
    .map(function(unlock) {
      let id = unlock.id
      let wtoFree = freeHeaders.contains(id)
      let locName = loc($"{id}/name", id)
      let obtain = loc("wto/showAllVehicles/obtainBackground")
      return {
        id
        wtoFree
        headerName = wtoFree || isUnlockOpened(id) ? locName : $"[{obtain}] {locName}"
        searchName = utf8ToLower($"{locName} {id}")
      }
    })
