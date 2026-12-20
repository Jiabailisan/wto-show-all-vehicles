    info = missingSelection(p) != null ? { title = missingSelection(p).label, image = missingSelection(p).image,
      desc = "", progress = null, mainCond = "", multDesc = "", conds = "", price = "" }
      : decal == null && damageDecalType == null ? null : getInfoView(decal, damageDecalType)
