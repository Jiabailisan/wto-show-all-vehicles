    && (searchName == "" || utf8ToLower(id).indexof(searchName) != null || utf8ToLower(getDecorator(id, decorType)?.getLocalizedName() ?? "").indexof(searchName) != null))
