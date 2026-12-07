  function updateButtons() {
    let title = this.getSelTitle(this.scene.findObject("titles_list"))
    if (!title) {
      showObjById("btn_wto_obtain_title", false, this.scene)
      showObjById("btn_fav", false, this.scene)
      showObjById("btn_apply", false, this.scene)
      return
    }

    let isOwn = this.isOwnTitle(title)
    showObjById("btn_wto_obtain_title", !isOwn, this.scene)
    let favBtnObj = showObjById("btn_fav", !isOwn, this.scene)
    if (!isOwn)
      favBtnObj.setValue(isUnlockFav(title)
        ? loc("preloaderSettings/untrackProgress")
        : loc("preloaderSettings/trackProgress"))

    showObjById("btn_apply", isOwn, this.scene)
  }