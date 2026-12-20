  let seen = {}
  foreach (c in getCollectionsList()) {
    seen[c.locId] <- true
