  function onBackground(id) {
    if (getProfileHeaderBackgrounds().findvalue(@(entry) entry.id == id)?.wtoPlaceholder ?? false)
      return
