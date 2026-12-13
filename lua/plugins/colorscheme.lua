return {
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    opts = function()
      local palette = require("gruvbox").palette

      return {
        contrast = "hard",
        transparent_mode = true,
        overrides = {
          CursorLine = { bg = palette.dark0_soft },
          CursorLineNr = { fg = palette.bright_yellow, bg = "NONE", bold = true },
          NormalFloat = { bg = "NONE" },
          FloatBorder = { fg = palette.dark3, bg = "NONE" },
          FloatTitle = { bg = "NONE" },
          Pmenu = { bg = "NONE" },
          PmenuSbar = { bg = "NONE" },
          PmenuSel = { fg = palette.dark0, bg = palette.bright_blue, bold = true },
          Search = { fg = palette.dark0, bg = palette.bright_yellow, bold = true },
          IncSearch = { fg = palette.dark0, bg = palette.bright_orange, bold = true },
          Visual = { bg = palette.dark2 },
          StatusLine = { bg = "NONE" },
          StatusLineNC = { bg = "NONE" },
          TabLine = { bg = "NONE" },
          TabLineFill = { bg = "NONE" },
          WinBar = { bg = "NONE" },
          WinBarNC = { bg = "NONE" },
          TreesitterContext = { bg = "NONE" },
          TreesitterContextLineNumber = { bg = "NONE" },
        },
      }
    end,
    config = function(_, opts)
      vim.o.background = "dark"
      require("gruvbox").setup(opts)
    end,
  },
}
