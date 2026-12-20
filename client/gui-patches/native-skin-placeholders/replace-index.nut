function appendSkinCatalogRows(unitName, decorators, items) {
  let seen = {}
  let coupons = {}
  foreach (decorator in decorators) {
    if (decorator == null)
      continue
    seen[decorator.id] <- true
    let coupon = decorator.getCouponItemdefId()
    if (coupon != null)
      coupons[coupon.tostring()] <- true
  }
  eachMissingSkin(skinRowsFor(unitName), seen, coupons, function(_row, text) {
    items.append({ text, enabled = false })
  })
}

function delayedDownloadEnabledMsg() {
