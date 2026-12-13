-- Blink.cmp customizations (LazyVim handles most config via extras.coding.blink)
return {
  {
    "saghen/blink.cmp",
    -- Warm up signature help when an LSP attaches. LazyVim also loads Blink
    -- on InsertEnter and CmdlineEnter, including in buffers without an LSP.
    event = "LspAttach",
    cmd = "BlinkCmp",
    opts = {
      sources = {
        providers = {
          buffer = {
            enabled = function()
              return vim.bo.filetype == "markdown" or vim.bo.filetype == "text"
            end,
          },
        },
      },
      -- Blink owns signature help; Noice still handles hover and messages.
      signature = { enabled = true },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            -- Let Blink's preset handle this key instead of the built-in popup.
            { "<c-k>", false, mode = "i", desc = "Signature Help" },
          },
        },
      },
    },
  },
}
