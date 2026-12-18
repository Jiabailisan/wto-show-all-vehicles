    function onClick(evt) {
      if (pageInputBlocked.get())
        return
      choose(country, m.id)
      if (evt?.button == 1 && !m.unlocked)
        eventbus_send("wto.obtainMedal", { openId = pageOpenId, id = m.id, menu = true })
    }
