    let flagsBlk = get_avail_ship_flags_blk() ?? getShipFlags()
    if (flagsBlk != null)
      resBlk.setFrom(flagsBlk)
