    get_decals_blk(resBlk)
    let index = DataBlock()
    index.tryLoad("dldata/downloadable_decals.blk")
    indexDecalTextures(index)
    for (local i = 0; i < resBlk.blockCount(); ++i) {
      let entry = resBlk.getBlock(i)
      if ((entry?.category ?? "") != "")
        continue
      let [cat, grp] = decalGroup(entry.getBlockName())
      entry.category = cat
      if ((entry?.group ?? "") == "")
        entry.group = grp
    }
