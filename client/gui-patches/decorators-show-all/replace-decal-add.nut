    addDecorator = function(decoratorName) {
      if (decoratorName != "" && !this.isAllowed(decoratorName))
        return false
      return set_decal_in_slot(decoratorName)
    }
