    let markup = handyman.renderCached("%gui/commonParts/imgFrame.tpl", { items })
    this.guiScene.replaceContentFromText(decalsListObj, markup, markup.len(), this)