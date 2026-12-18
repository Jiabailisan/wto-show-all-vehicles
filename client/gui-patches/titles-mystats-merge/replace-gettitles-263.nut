function getTitles(showHidden = false) {
  let titles = clone (myStats?.titles ?? [])
  foreach (u in getUnlocksByTypeInBlkOrder("title")) {
    let id = u?.id ?? ""
    if (id != "" && isUnlockOpened(id, UNLOCKABLE_TITLE) && !titles.contains(id))
      titles.append(id)
  }
  if (showHidden)
    return titles

  return titles.filter(@(id) getUnlockById(id) != null)
}
