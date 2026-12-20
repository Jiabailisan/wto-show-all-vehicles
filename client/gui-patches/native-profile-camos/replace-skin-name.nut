  let mapped = skinsLocalization?[skinId]
  let locKey = mapped ?? skinId
  let val = loc(locKey, "")
  if (val != "" && val != locKey && val != $"#{locKey}")
    return val
  return resolveSkinName(skinId)