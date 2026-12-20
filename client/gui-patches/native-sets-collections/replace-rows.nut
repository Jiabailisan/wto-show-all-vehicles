  let rows = list.map(@(c) { uid = c.uid, text = c.getLocName() })
  foreach (i, id in catalogIds("collection")) {
    if (id in seen)
      continue
    let text = placeholderLabel(id)
    if (nameFilter == "" || utf8ToLower(text).indexof(nameFilter) != null)
      rows.append({ uid = -1 - i, text, placeholder = true })
  }
  page.set({ openId, onlyUncompleted, selectedUid, selectedId, info = getInfo(collection, decorator),
    totalText = loc("profile/collections/totalReceived", { count = completed }),
    collections = rows,
