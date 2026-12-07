function getTitles(showHidden = false) {
  let titles = clone (myStats?.titles ?? [])
  foreach (u in getUnlocksByTypeInBlkOrder("title")) {
    let id = u?.id ?? ""
    if (id != "" && isUnlockOpened(id, UNLOCKABLE_TITLE) && !titles.contains(id))
      titles.append(id)
  }
  if (showHidden)
    return titles

  for (local i = titles.len() - 1; i >= 0 ; --i) {
    let titleUnlock = getUnlockById(titles[i])
    if (!titleUnlock)
      titles.remove(i)
  }

  return titles
}