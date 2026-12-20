function mkTile(t, uid, size, stateFor, isPrize = false) {
  if (t?.wtoMissing)
    return { size, clipChildren = true, valign = ALIGN_CENTER,
      children = textArea("".concat(loc("wto/showAllVehicles/catMissing"), " ", t.id),
        fontSmall, cssColors.commonTextColor) }
  let sf = stateFor($"{uid}_{t.id}")
