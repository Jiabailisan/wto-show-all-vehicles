function grantProfileDecal(decal) {
  if (!isInMenu.get() || decal == null || decal.isUnlocked())
    return
  let id = decal.id
  wtoObtain({ id, resourceKey = id, kind = "decal" }, function() {
    broadcastEvent("ProfileUpdated")
    broadcastEvent("UnlocksCacheInvalidate")
    if (page == null)
      return
    let cache = getDecalsCache()
    page.decals = cache.decals
    page.totalReceived = cache.totalReceived
    refreshShownPage()
  })
}

let decalButtonActions = freeze({
  btn_wto_obtain_decal = grantProfileDecal
