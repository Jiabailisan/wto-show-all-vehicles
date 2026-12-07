addListenersWithoutEnv({
  ItemsShopUpdate = onEventItemsShopUpdate
  LoginComplete = @(_) invalidateSkinsCache()
  SignOut = @(_) invalidateSkinsCache()
}, g_listener_priority.CONFIG_VALIDATION)