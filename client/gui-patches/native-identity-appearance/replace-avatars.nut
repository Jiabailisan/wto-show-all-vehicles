  let known = {}
  foreach (entry in items)
    known[entry.unlockId] <- true
  foreach (id in catalogIds("pilot"))
    if (!(id in known))
      items.append({ unlockId = id, enabled = false,
        image = null, wtoLabel = placeholderLabel(id) })

  return items
}
