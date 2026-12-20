  wtoGroups = null
  getCategories = @() this.getDecorCache().categories
  wtoKind = @() ({ decal = "decal", attachable = "attachable", ship_flag = "flag" })?[this.curDecorType.resourceType] ?? ""
  function getDecorCache() {
    if (this.wtoGroups == null) {
      let tag = this.curUnit.unitType.tag
      let sourceGroups = getCachedDataByType(this.curDecorType, tag)
      this.wtoGroups = extendGroups(sourceGroups, this.wtoKind(), tag)
    }
    return this.wtoGroups
  }

  function missingButtons(cat = null, group = null) {
    let res = []
    if (this.filtersOptions.onlyRecieved)
      return res
    let kind = this.wtoKind()
    foreach (id, row in this.getDecorCache().missing) {
      if (cat != null && (cat != row.category || (group != null && group != row.group)))
        continue
      if (matchesMissing(id, this.filtersOptions, kind))
        res.append({ id = $"wto_missing_{id}", decoratorId = "", ratio = 1,
          tooltipText = missingLabel(id, kind), slotText = $"[{loc("wto/showAllVehicles/catMissing")}]" })
    }
    if ((cat == null || cat == DAMAGE_DECALS_CATEGORY_ID) && this.wtoDamageTab())
      foreach (id in catalogIds("damage"))
        if ((!this.isDamageDecalsAvailable() || getDamageDecalTypeById(id) == null) && matchesMissing(id, this.filtersOptions, "damage"))
          res.append({ id = $"wto_damage_{id}", decoratorId = "", ratio = 1,
            tooltipText = missingLabel(id, "damage"), slotText = $"[{loc("wto/showAllVehicles/catMissing")}]" })
    return res
  }

  wtoDamageTab = @() this.curDecorType?.name == "DECALS" && (this.curUnit?.isTank() ?? false)