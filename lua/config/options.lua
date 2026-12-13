-- Make Mason-installed tools available before lazy-loaded plugins initialize.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
local path = vim.split(vim.env.PATH or "", ":", { plain = true })
path = vim.tbl_filter(function(dir)
  return dir ~= mason_bin
end, path)
table.insert(path, 1, mason_bin)
vim.env.PATH = table.concat(path, ":")

-- No remote plugins are used (rplugin is disabled in lazy.lua), so skip the language providers.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.g.snacks_animate = false

-- Dedicated formatters own formatting; ESLint still provides diagnostics and code actions.
vim.g.lazyvim_eslint_auto_format = false
