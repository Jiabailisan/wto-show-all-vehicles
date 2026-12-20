function getSingleDecor(decorId, decType) {
  let dblk = getDecorTypeBlk(decType.name)?[decorId]
  if (isEmpty(dblk))
    return null