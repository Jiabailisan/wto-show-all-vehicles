      function onClick(evt) {
        if (evt?.button == 1 && !item.isOwn) {
          select()
          send("obtainMenu", idx)
          return
        }
        if ((evt?.button ?? 0) != 0)
