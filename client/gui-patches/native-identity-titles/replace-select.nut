    if (item != null && item.name == null)
      return selectedTitleInfo.set(null)
    if (markSeen && item != null && idx != selectedTitleInfo.get()?.idx)
