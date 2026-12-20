  if (shouldCache)
    downloadableSkins[unitName] <- res
}

function getDownloadableSkins(unitName, skinType) {
  updateDownloadableSkins(unitName, skinType)
  return downloadableSkins?[unitName].skinIds ?? []
}

function getSuggestedSkins(unitName, skinType) {
  updateDownloadableSkins(unitName, skinType)
  return downloadableSkins?[unitName].suggestedSkinIds ?? {}
}
