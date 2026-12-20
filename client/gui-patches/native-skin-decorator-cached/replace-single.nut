function getSingleDecor(decorId, decType) {
  let dblk = getDecorTypeBlk(decType.name)?[decorId]
  if (isEmpty(dblk)) {
    if (decType.name == "SKINS" && isCachedSkin(decorId))
      return Decorator(decorId, decType)
    return null
  }