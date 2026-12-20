  let known = {}
  foreach (entry in profileAvatarFrames)
    known[entry.unlockId] <- true
  foreach (id in catalogIds("frame"))
    if (!(id in known))
      profileAvatarFrames.append({ id, unlockId = id, enabled = false,
        image = null, wtoLabel = placeholderLabel(id) })

  return profileAvatarFrames
}
