local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local clone = vim.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath }):wait()
  if clone.code ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n" .. (clone.stderr or ""), "ErrorMsg" } }, true, {})
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "plugins" },
  },
  defaults = { lazy = true, version = false },
  install = { colorscheme = { "gruvbox", "habamax" } },
  -- No plugin needs luarocks; skip hererocks setup and its health errors.
  rocks = { enabled = false },
  -- Avoid a separate Git check and plugin spec polling loop in every editor pane.
  checker = { enabled = false }, -- :Lazy check on demand
  change_detection = { enabled = false }, -- restart after changing plugin specs
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "netrwPlugin",
        "tarPlugin",
        "tutor",
        "zip",
        "rplugin",
        "spellfile",
      },
    },
  },
})
