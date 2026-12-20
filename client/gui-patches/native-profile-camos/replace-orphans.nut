  if ("wto_missing" in tree) {
    treeData.append({ id = "wto_missing", itemText = "#wto/showAllVehicles/catMissing", hidden = false })
    foreach (kind in ["skin", "market"])
      if (kind in tree.wto_missing)
        treeData.append({ id = $"wto_missing/{kind}", hidden = false,
          itemText = kind == "market" ? "#wto/showAllVehicles/catmarket" : "#wto/showAllVehicles/catSkin" })
  }
  return treeData
}
