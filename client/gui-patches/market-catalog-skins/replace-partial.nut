  if (shouldCache)
    downloadableSkins[unitName] <- res
  // Keep partial results for this call only; retry missing itemdefs next time.
  return res
}

function getDownloadableSkins(unitName, skinType) {
  return updateDownloadableSkins(unitName, skinType).skinIds
}

function getSuggestedSkins(unitName, skinType) {
  return updateDownloadableSkins(unitName, skinType).suggestedSkinIds
}
