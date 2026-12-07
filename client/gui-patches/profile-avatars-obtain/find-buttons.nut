  function updateButtons() {
    let option = this.getListItems()?[this.getSelIconIdx()]
    if (option == null) {
      showObjById("btn_select", false, this.scene)
      showObjById("btn_fav",  false, this.scene)
      return
    }