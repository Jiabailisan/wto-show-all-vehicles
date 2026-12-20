    let extra = this.missingButtons(categoryId, groupId)
    if (extra.len() == 0 && damageDecalButtons.len() == 0 && (!decorIds || decorIds.len() == 0))
      return ""
