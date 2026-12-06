    isVisible = function(block, decorator) {
      if (!block)
        return true
      if (!this.isAllowed(block.getBlockName()))
        return false
      return true
      if (block?.psn && !isSony)
        return false