      let country = cb.getStr("country", "")
      if (country == "")
        continue
      if (cb?.hideUntilUnlocked && !this.isMedalUnlocked(name))
        continue