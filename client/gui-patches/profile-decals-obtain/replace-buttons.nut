  function updateDecalButtons(decal) {
    if (!decal) {
      showObjById("btn_wto_obtain_decal", false, this.scene)
      showObjectsByTable(this.scene, {
        btn_buy_decorator              = false
        btn_fav                        = false
        btn_preview                    = false
        btn_use_decorator              = false
        btn_add_favorite               = false
        btn_store                      = false
        btn_marketplace_consume_coupon = false
        btn_marketplace_find_coupon    = false
        btn_go_to_collection           = false
      })
      return
    }

    if (!checkObj(this.scene.findObject("btn_wto_obtain_decal"))) {
      let buyDecalBtn = this.scene.findObject("btn_buy_decorator")
      if (checkObj(buyDecalBtn)) {
        let btnBlk = "Button_text {\n  id:t='btn_wto_obtain_decal'\n  text:t='#wto/showAllVehicles/obtainDecal'\n  on_click:t='onObtainCurrentDecal'\n  showButtonImageOnConsole:t='no'\n  visualStyle:t='secondary'\n  class:t='image'\n  img { background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }\n  ButtonImg {}\n  buttonWink {}\n}"
        this.guiScene.prependWithBlk(buyDecalBtn.getParent(), btnBlk, this)
      }
    }
    showObjById("btn_wto_obtain_decal", isInMenu.get() && !decal.isUnlocked(), this.scene)