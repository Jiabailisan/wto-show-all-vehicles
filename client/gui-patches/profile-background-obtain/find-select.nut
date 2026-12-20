    if (this.draft == null || !this.headerPicker || getProfileHeaderBackgrounds().findvalue(@(item) item.id == id) == null)
      return
    this.draft.appearance.background <- id
