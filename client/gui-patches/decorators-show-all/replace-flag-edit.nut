    enterEditMode = function(flagName) {
      let available = get_avail_ship_flags_blk()
      if (available != null && flagName != get_default_ship_flag() && available.getBlockByName(flagName) == null)
        return false
      let enterResult = enter_ship_flags_mode()
