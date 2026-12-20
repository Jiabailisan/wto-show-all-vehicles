function mkDescView(skin) {
  if (skin?.wtoMissing)
    return { id = skin.skinId, image = "#ui/gameuiskin#locked.svg", skinName = skin.skinName,
      skinDesc = skin.skinId, unlocked = false, canPreview = false, canAddFav = false }
  let view = getSkinDescView(skin)
