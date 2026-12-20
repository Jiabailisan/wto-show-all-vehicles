  if (item.name == null)
    return {
      key = $"wtoPlaceholderTitle_{idx}"
      xmbNode
      pos = [margin + (idx % view.columns) * (view.titleWidth + margin), margin + lineY]
      size = [view.titleWidth, height]
      valign = ALIGN_CENTER
      children = mkText(item.text, font, cssColors.commonTextColor, { pos = [textPad, 1] })
    }
  let focusInitial = @() gui_scene.setXmbFocus(xmbNode)
