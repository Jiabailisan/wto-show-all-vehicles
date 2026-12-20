// Built-in modes without an unlock requirement remain usable.
let missingShowcase = @(mode) mode?.isDisabled != null && getUnlockById(mode.terseName) == null
let missingOption = @(id) { text = placeholderLabel(id), isDisabled = true, hintForDisabled = "" }

function getCatalogShowcaseOptions() {
  let seen = {}
  let options = pageTypes.map(function(mode) {
    seen[mode.terseName] <- true
    if (missingShowcase(mode))
      return missingOption(mode.terseName)
    return { text = loc(mode.locName), isDisabled = mode?.isDisabled() ?? false,
      hintForDisabled = mode?.hintForDisabled() ?? "" }
  })
  foreach (id in catalogIds("showcase_type"))
    if (!(id in seen))
      options.append(missingOption(id))
  return options
}

function getShowcaseEditor(terseInfo) {
