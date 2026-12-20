  profileHeaderBackgrounds = getUnlocksByTypeInBlkOrder("background")
    .filter(@(unlock) isUnlockVisible(unlock) || isUnlockOpened(unlock.id))
    .map(function(unlock) {
      let locName = loc($"{unlock.id}/name")
      return {
        id = unlock.id
        headerName = locName
        searchName = utf8ToLower(locName)
      }
    })
