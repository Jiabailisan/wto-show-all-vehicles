    if (this.isDamageDecalsAvailable())
      showObjById($"category_{DAMAGE_DECALS_CATEGORY_ID}", this.getFilteredDamageDecals().len() > 0, listObj)
