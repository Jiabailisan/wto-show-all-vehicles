        buttonWink {}
        ButtonImg {}
        visualStyle:t="secondary"
      }
      <<^unlocked>>
      Button_text {
        id:t='btn_wto_obtain_skin'
        text:t='#wto/showAllVehicles/obtainSkin'
        on_click:t='onObtainCurrentSkin'
        showButtonImageOnConsole:t='no'
        class:t='image'
        img{ background-image:t='#ui/gameuiskin#sh_unlockachievement.svg' }
        buttonWink {}
        ButtonImg {}
        visualStyle:t="secondary"
      }
      <</unlocked>>
      <<#canAddFav>>