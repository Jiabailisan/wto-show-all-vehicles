    onClick = choose
    onDoubleClick = @() act("activate", { idx })
    onHover
    onDetach = function() { hover.set(0); hideTooltipCard(key) }
