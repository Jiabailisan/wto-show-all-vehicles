function getTitles(showHidden = false) {
  let titles = myStats?.titles ?? []
  if (showHidden)
    return titles

  return titles.filter(function(id) {
    let titleUnlock = getUnlockById(id)
    return titleUnlock != null && !titleUnlock?.hidden
  })
}
