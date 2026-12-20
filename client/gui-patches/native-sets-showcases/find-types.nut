    types = pageTypes.map(@(mode) { text = loc(mode.locName), isDisabled = mode?.isDisabled() ?? false,
      hintForDisabled = mode?.hintForDisabled() ?? "" })
