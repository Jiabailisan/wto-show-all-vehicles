  let known = {}
  foreach (entry in profileHeaderBackgrounds)
    known[entry.id] <- true
  foreach (id in catalogIds("background"))
    if (!(id in known))
      profileHeaderBackgrounds.append({ id, wtoPlaceholder = true,
        headerName = placeholderLabel(id), searchName = utf8ToLower(id) })

  return profileHeaderBackgrounds
}
