    let extra = this.missingButtons()
    if (extra.len() == 0 && filteredDecors.len() == 0 && damageDecalButtons.len() == 0)
      return ""

    let view = this.getDecorButtonsView(filteredDecors)
    view.buttons.extend(damageDecalButtons)
    view.buttons.extend(extra)
    return handyman.renderCached("%gui/commonParts/imageButton.tpl", view)
