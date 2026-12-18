    children = selected.get() != idx ? art : [...art, selectedFrame,
      @() { watch = obtainOpen, size = FLEX, halign = ALIGN_CENTER, valign = ALIGN_CENTER,
        children = obtainOpen.get() ? obtainMenu : null }]
