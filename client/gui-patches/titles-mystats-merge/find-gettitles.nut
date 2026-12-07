function getTitles(showHidden = false) {
  let titles = (myStats?.titles ?? [])
  if (showHidden)
    return titles

  for (local i = titles.len() - 1; i >= 0 ; --i) {
    let titleUnlock = getUnlockById(titles[i])
    if (!titleUnlock || titleUnlock?.hidden)
      titles.remove(i)
  }

  return titles
}