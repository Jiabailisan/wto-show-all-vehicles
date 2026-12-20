  let views = filteredDecals.map(function(v) {
    if (v?.wtoMissing)
      return missingTile(v.id)
    let decorator = v.decal
