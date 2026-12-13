return {
  "folke/persistence.nvim",
  config = function(_, opts)
    local persistence = require("persistence")
    persistence.setup(opts)
    -- Keep restores available, but don't replace a working session from a
    -- headless check or an editor explicitly launched without history.
    if vim.o.shadafile == "NONE" or vim.tbl_contains(vim.v.argv, "--headless") then
      persistence.stop()
    end
  end,
}
