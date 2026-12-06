    let contentObj = this.getContentObj(listId)
    this.guiScene.replaceContentFromText(contentObj, blk, blk.len(), this)
    contentObj.setValue(selIdx)
    this.isPageFill = false
  }