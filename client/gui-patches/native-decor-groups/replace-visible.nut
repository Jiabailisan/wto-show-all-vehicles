  function needShowCategory(categoryId, groups, emptyGroups = null) {
    if (!this.filtersOptions.onlyRecieved && this.missingButtons(categoryId).len() > 0)
      return true
    let catGroupNames = this.getDecorCache().catToGroupNames
