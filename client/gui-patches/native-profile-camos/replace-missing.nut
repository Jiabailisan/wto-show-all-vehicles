  let decorator = getDecoratorById(name)
  if (decorator == null)
    return { skinName = placeholderLabel(name), image = "#ui/gameuiskin#locked.svg", unlocked = false,
      canAddFav = false, conditions = [], wtoMissing = true }

  return {
    skinName = decorator.getName()
