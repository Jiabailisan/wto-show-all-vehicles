  publishSkin(skins?[idx])
  if (skins?[idx] != null && !skins[idx]?.wtoMissing)
    saveSkinSelection(state.category, state.skin)
