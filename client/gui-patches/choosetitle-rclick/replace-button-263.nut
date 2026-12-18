  let obtain = function() {
    let selected = selectedTitleInfo.get()
    return { watch = selectedTitleInfo, children = selected == null || selected.isOwn ? null
      : button({ id = "btn_wto_obtain_title", margin = 0, text = loc("wto/showAllVehicles/obtainTitleItem") },
          @() send("obtain", selected.idx)) }
  }
  let applyState = Watched(0)
