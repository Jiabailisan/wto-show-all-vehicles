    onClick = function(evt) {
      if (evt.button == 1 && !enabled) {
        hideTooltipCard(key)
        obtainOpen.set(true)
        act("select", { idx })
      }
      else if (evt.button <= 0)
        choose()
    }
    onDoubleClick = @() act("activate", { idx })
    onHover = function(on) {
      if (!on)
        obtainOpen.set(false)
      onHover(on)
    }
    onDetach = function() { obtainOpen.set(false); hover.set(0); hideTooltipCard(key) }
