    let isInEditMode = this.currentState & decoratorEditState.EDITING
    this.updateBackButton()

    local wtoSkinDec = skinDecorator
    if (wtoSkinDec == null && this.previewSkinId && this.skinList) {
      let wtoSkinIdx = this.skinList.values.indexof(this.previewSkinId) ?? -1
      wtoSkinDec = this.skinList.decorators?[wtoSkinIdx]
    }
    let canWtoObtainSkin = !isInEditMode && !this.decorMenu?.isOpened
      && wtoSkinDec != null && !wtoSkinDec.isUnlocked()
    if (!checkObj(this.scene.findObject("btn_wto_obtain_skin"))) {
      let buySkinBtn = this.scene.findObject("btn_buy_skin")
      if (checkObj(buySkinBtn)) {
        let btnBlk = "Button_text {\n  id:t='btn_wto_obtain_skin'\n  text:t='#wto/showAllVehicles/obtainSkin'\n  on_click:t='onObtainPreviewSkin'\n  showButtonImageOnConsole:t='no'\n  visualStyle:t='secondary'\n  skip-navigation:t='yes'\n  class:t='image'\n  buttonWink {}\n  img { background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }\n  ButtonImg {}\n}"
        this.guiScene.prependWithBlk(buySkinBtn.getParent(), btnBlk, this)
      }
    }
    showObjById("btn_wto_obtain_skin", canWtoObtainSkin, this.scene)
    if (!checkObj(this.scene.findObject("hint_btn_wto_obtain_skin"))) {
      let hintBuyBtn = this.scene.findObject("hint_btn_buy_skin")
      if (checkObj(hintBuyBtn)) {
        let hintBlk = "Button_text {\n  id:t='hint_btn_wto_obtain_skin'\n  margin-top:t='@blockInterval'\n  text:t='#wto/showAllVehicles/obtainSkin'\n  on_click:t='onObtainPreviewSkin'\n  showButtonImageOnConsole:t='no'\n  visualStyle:t='secondary'\n  skip-navigation:t='yes'\n  class:t='image'\n  buttonWink {}\n  img { background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }\n  ButtonImg {}\n}"
        this.guiScene.prependWithBlk(hintBuyBtn.getParent(), hintBlk, this)
      }
    }
    showObjById("hint_btn_wto_obtain_skin", canWtoObtainSkin, this.scene)