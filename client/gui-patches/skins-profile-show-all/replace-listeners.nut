addListenersWithoutEnv({
  ItemsShopUpdate = onEventItemsShopUpdate
  ProfileUpdated = @(_) invalidateSkinsCache()
  UnlocksCacheInvalidate = @(_) invalidateSkinsCache()
  LoginComplete = @(_) invalidateSkinsCache()
  SignOut = @(_) invalidateSkinsCache()
}, g_listener_priority.CONFIG_VALIDATION)