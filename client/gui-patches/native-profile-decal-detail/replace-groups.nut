  let data = getDecalsCache()
  page = mkDecalsPageState(openId, data, getDecalsTreeData(data.groups), selection)
