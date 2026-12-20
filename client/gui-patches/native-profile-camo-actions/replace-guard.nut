function previewSkin() {
  if (state == null || state.skins.findvalue(@(s) s.skinId == state.skin)?.wtoMissing)
    return
  let decorator = getDecoratorById(state.skin)
