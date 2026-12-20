  if (ownMedal && !desc?.wtoMissing)
    desc.isFav <- favorite ? toggleUnlockFav(id) : isUnlockFav(id)
