    let known = {}
    foreach (entry in titlesData)
      known[entry.name] <- true
    foreach (id in catalogIds("title"))
      if (!(id in known))
        // Keep name null: the native Obtain handler rejects empty names.
        titlesData.append({ name = null, text = placeholderLabel(id),
          isOwn = false, isUnseen = false, tooltipId = null })

    local titleWidth = getStringWidthPx(titlesData.map(@(t) t.text), "fontNormal", this.guiScene)