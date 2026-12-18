function grantProfileSkin(id) {
  if (!isInMenu.get() || state == null || !isShown)
    return
  let skin = state.skins.findvalue(@(s) s.skinId == id)
  if (skin == null || skin.isUnlocked)
    return
  wtoObtain({ id, resourceKey = id, kind = "skin" }, function() {
    broadcastEvent("ProfileUpdated")
    broadcastEvent("UnlocksCacheInvalidate")
    getSkinsCache().clear()
    if (state == null)
      return
    let { skins, totalReceived } = getSkinsList()
    state.skins = skins
    state.totalReceived = totalReceived
    state.treeData = getSkinsTreeData(skins)
    setSkinsPageField("totalText", loc("profile/skins/totalReceived", { count = totalReceived }))
    publishFilters()
    updateTree()
  })
}

let actions = {
  obtain = @(_) grantProfileSkin(state.skin)
