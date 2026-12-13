return {
  "windwp/nvim-ts-autotag",
  -- The plugin attaches its first buffer on InsertEnter.
  event = function()
    return { "InsertEnter" }
  end,
}
