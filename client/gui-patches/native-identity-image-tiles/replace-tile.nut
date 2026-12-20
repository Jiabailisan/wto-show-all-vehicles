  let key = $"profileImage_{isAvatar}_{idx}"
  if (item?.wtoLabel != null)
    return {
      key
      size = cell
      padding = gap
      clipChildren = true
      valign = ALIGN_CENTER
      children = textArea(item.wtoLabel, fontsState.get("small"), cssColors.commonTextColor,
        { halign = ALIGN_CENTER })
    }
