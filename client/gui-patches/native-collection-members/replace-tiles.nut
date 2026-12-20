    foreach (member in this.missingMembers)
      items.insert(member.idx, { id = member.id, isUnlocked = false, wtoMissing = true })
    return { uid = this.uid, items,
      mainPrize = prizeTile.__update({ topLeftText = loc("reward"),
        topRightText = prizeTile.isUnlocked ? "" : $"{count}/{items.len()}",
