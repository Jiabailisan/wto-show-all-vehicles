    if (filteredDecors.len() == 0 && damageDecalButtons.len() == 0)
      return ""

    let view = this.getDecorButtonsView(filteredDecors)
    view.buttons.extend(damageDecalButtons)
    return handyman.renderCached("%gui/commonParts/imageButton.tpl", view)
