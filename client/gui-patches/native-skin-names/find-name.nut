      if (name == "") {
        if (isDefaultSkin(decoratorName))
          decoratorName = loc($"{unitName}/default", loc("default_skin_loc"))

        name = loc(decoratorName)
      }