  tdiv {
    position:t='relative'
    flow:t='horizontal'
    margin-top:t='13@sf/@pf'
    <<#canObtain>>
    Button_text {
      id:t='btn_wto_obtain_medal'
      text:t='#wto/showAllVehicles/obtainMedal'
      on_click:t='onObtainCurrentMedal'
      showButtonImageOnConsole:t='no'
      visualStyle:t='secondary'
      class:t='image'
      img{ background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }
      ButtonImg {}
      buttonWink {}
    }
    <</canObtain>>
    Button_text{
      id:t='checkbox_favorites'
      position:t='relative'
      visualStyle:t='secondary'
      text:t='#mainmenu/UnlockAchievementsToFavorite'
      tooltip:t=''
      unlockId:t=''
      btnName:t='LT'
      isChecked:t='no'
      on_click:t='unlockToFavorites'

      ButtonImg {}
      buttonWink {}
    }
  }