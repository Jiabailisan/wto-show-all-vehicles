    return { uid = this.uid, items,
      mainPrize = prizeTile.__update({ topLeftText = loc("reward"),
        topRightText = prizeTile.isUnlocked ? "" : $"{count}/{this.collectionItems.len()}",
