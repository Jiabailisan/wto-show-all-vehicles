          !(desc?.canObtain ?? false) ? null : button({ id = "btn_wto_obtain_medal",
            margin = [px("13@sf/@pf"), 0, 0, 0],
            visualStyle = "secondary", text = loc("wto/showAllVehicles/obtainMedal") },
            @() pageInputBlocked.get() ? null : eventbus_send("wto.obtainMedal",
              { openId = pageOpenId, id = shownMedal.get(), menu = false }))
          isFav == null ? null : button({ id = "checkbox_favorites", visualStyle = "secondary", hotkey = "J:LT",
