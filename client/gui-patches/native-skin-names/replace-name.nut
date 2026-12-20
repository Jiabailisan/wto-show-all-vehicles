      if (name == "") {
        if (isDefaultSkin(decoratorName))
          name = loc($"{unitName}/default", loc("default_skin_loc"))
        else
          name = resolveSkinName(decoratorName)
      }