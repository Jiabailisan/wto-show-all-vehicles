  if (isOwnStats) {
    let seen = {}
    foreach (items in medals)
      foreach (item in items)
        seen[item.id] <- true
    foreach (id in missingIds("medal", seen)) {
      let country = catalogMeta("medal", id)
      if (country not in medals)
        medals[country] <- []
      medals[country].append({ id, unlocked = false, image = "#ui/gameuiskin#locked.svg",
        searchId = utf8ToLower(id), searchName = utf8ToLower(loc($"{id}/name", id)) })
    }
  }
  return { medals, totalText = loc("profile/medals/totalReceived", { count = totalReceived }) }
