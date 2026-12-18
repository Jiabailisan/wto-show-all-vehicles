  function updateButtons() {
    let option = this.getListItems()?[this.getSelIconIdx()]
    if (option == null) {
      showObjById("btn_wto_obtain_image", false, this.scene)
      showObjById("btn_select", false, this.scene)
      showObjById("btn_fav",  false, this.scene)
      return
    }

    if (!checkObj(this.scene.findObject("btn_wto_obtain_image"))) {
      let favBtn = this.scene.findObject("btn_fav")
      if (checkObj(favBtn)) {
        let btnBlk = "Button_text {\n  id:t='btn_wto_obtain_image'\n  text:t='#wto/showAllVehicles/obtainFrame'\n  on_click:t='onObtainCurrentImage'\n  showButtonImageOnConsole:t='no'\n  visualStyle:t='secondary'\n  class:t='image'\n  img { background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }\n  buttonWink {}\n  ButtonImg {}\n}"
        this.guiScene.prependWithBlk(favBtn.getParent(), btnBlk, this)
      }
    }
    let canWtoObtain = !(option?.enabled ?? false) && (option?.unlockId ?? "") != ""
    let obtainBtn = showObjById("btn_wto_obtain_image", canWtoObtain, this.scene)
    if (canWtoObtain && checkObj(obtainBtn))
      obtainBtn.setValue(loc(this.currentListId == "pilotIcon"
        ? "wto/showAllVehicles/obtainAvatar"
        : "wto/showAllVehicles/obtainFrame"))
