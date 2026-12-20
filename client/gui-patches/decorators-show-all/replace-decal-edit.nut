    enterEditMode = function(decoratorName) {
      if (decoratorName != "" && !this.isAllowed(decoratorName))
        return false
      return enter_decal_mode(decoratorName)
    }
