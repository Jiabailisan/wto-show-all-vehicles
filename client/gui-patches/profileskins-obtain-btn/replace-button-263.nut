function mkDescButtons() {
  let obtainBtn = button({ id = "btn_wto_obtain_skin", visualStyle = "secondary",
    text = loc("wto/showAllVehicles/obtainSkin") }, @() sendAction("obtain"))
