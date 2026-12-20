      if (resource != null)
        this.collectionItems.append(resource)
      else
        this.missingMembers.append({ idx = i, id = collectionItemsBlk.getParamValue(i) })
