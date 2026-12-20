    let resBlk = DataBlock()
    let baseBlk = get_skins_blk()
    if (baseBlk != null)
      resBlk.setFrom(baseBlk)
    foreach (row in cachedSkinEntries())
      if (resBlk.getBlockByName(row.key) == null) {
        let sub = resBlk.addBlock(row.key)
        // Non-empty marker: addDecorToCache drops empty DataBlocks via u.isEmpty().
        sub.setInt("costGold", -1)
      }
    cachedBlkByType[decorTypeName] <- resBlk