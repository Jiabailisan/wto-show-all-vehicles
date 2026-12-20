function grantWtoMedal(id) {
  if (!id || getUnlockById(id)?.type != "medal" || isUnlockOpened(id, UNLOCKABLE_MEDAL))
    return
  wtoObtain({ id, kind = "medal" }, function() {
    broadcastEvent("UnlocksCacheInvalidate")
  })
}

eventbus_subscribe("wto.obtainMedal", function(p) {
  let profile = profileWnd.get()
  if (profile == null || profile.openId != p.openId || profile.sheet != "Medal" || profile.inputBlocked)
    return
  if (getUnlockById(p.id)?.type != "medal")
    return
  if (!p.menu)
    return grantWtoMedal(p.id)
  openRightClickMenu([{ text = loc("wto/showAllVehicles/obtainMedal"),
    function action() {
      let current = profileWnd.get()
      if (current != null && current.openId == p.openId && current.sheet == "Medal")
        grantWtoMedal(p.id)
    }
  }], null)
})

function getMedalsByCountry(player, isOwnStats) {
