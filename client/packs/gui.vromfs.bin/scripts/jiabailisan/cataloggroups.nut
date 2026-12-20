from "%scripts/jiabailisan/catalogmodel.nut" import missingIds, catalogMeta, missingLabel, missingTexture, decalGroup
from "%sqstd/string.nut" import utf8ToLower
from "string" import split_by_chars

// Copy the menu structure only. Missing IDs never enter the native decorator lists.
function extendGroups(sourceGroups, kind, tag = null, known = null) {
  let categories = clone sourceGroups.categories
  let catToGroups = {}
  let catToGroupNames = {}
  let missing = {}
  let seen = known ?? {}
  foreach (cat, groups in sourceGroups.catToGroups) {
    catToGroups[cat] <- clone groups
    catToGroupNames[cat] <- clone sourceGroups.catToGroupNames[cat]
    if (kind == "decal")
      foreach (group, ids in groups)
        catToGroups[cat][group] = ids.filter(@(id) !missingTexture(id))
    if (known == null)
      foreach (ids in catToGroups[cat])
        foreach (id in ids)
          seen[id] <- true
  }
  foreach (id in missingIds(kind, seen)) {
    let [cat, group, types = ""] = kind == "decal" ? decalGroup(id)
      : split_by_chars(catalogMeta(kind, id), "|")
    if (tag != null && types != "" && !split_by_chars(types, ",").contains(tag))
      continue
    if (cat not in catToGroups) {
      categories.append(cat)
      catToGroups[cat] <- {}
      catToGroupNames[cat] <- []
    }
    if (group not in catToGroups[cat]) {
      catToGroups[cat][group] <- []
      catToGroupNames[cat].append(group)
    }
    missing[id] <- { id, category = cat, group, wtoMissing = true }
  }
  return { categories, catToGroups, catToGroupNames, missing }
}

function matchesMissing(id, options, kind = "decal") {
  let query = options?.searchName ?? ""
  return !(options?.onlyRecieved ?? false) && (query == ""
    || utf8ToLower(missingLabel(id, kind)).indexof(utf8ToLower(query)) != null)
}

return { extendGroups, matchesMissing }
