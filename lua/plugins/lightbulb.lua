return {
  "kosayoda/nvim-lightbulb",
  event = "LspAttach",
  -- Request code actions on a normal-mode pause. Leave Insert mode to completion.
  opts = { autocmd = { enabled = true, events = { "CursorHold" }, updatetime = -1 } },
}
