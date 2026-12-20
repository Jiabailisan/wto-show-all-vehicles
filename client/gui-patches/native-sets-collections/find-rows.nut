  page.set({ openId, onlyUncompleted, selectedUid, selectedId, info = getInfo(collection, decorator),
    totalText = loc("profile/collections/totalReceived", { count = completed }),
    collections = list.map(@(c) { uid = c.uid, text = c.getLocName() }),
