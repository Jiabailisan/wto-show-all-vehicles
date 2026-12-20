    let available = get_avail_ship_flags_blk()
    let catalog = getShipFlags()
    if (available == null)
      resBlk.setFrom(catalog)
    else {
      resBlk.setFrom(available)
      for (local i = 0; i < catalog.blockCount(); ++i) {
        let flag = catalog.getBlock(i)
        let id = flag.getBlockName()
        if (id == "" || !flag?.unlockId || resBlk.getBlockByName(id) != null)
          continue
        resBlk.addBlock(id).setFrom(flag)
      }
    }
