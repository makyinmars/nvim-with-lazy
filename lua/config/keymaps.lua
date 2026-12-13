vim.keymap.set("i", "kj", "<ESC>", { desc = "Exit insert mode" })
vim.keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode" })

vim.keymap.set({ "n", "x" }, "<leader>y", function()
  require("config.reference").copy(false)
end, { desc = "Copy File Reference" })
vim.keymap.set({ "n", "x" }, "<leader>Y", function()
  require("config.reference").copy(true)
end, { desc = "Copy File Reference and Code" })

vim.keymap.set("n", "<leader>za", "za", { desc = "Toggle fold under cursor" })
vim.keymap.set("n", "<leader>zc", "zM", { desc = "Close all folds" })
vim.keymap.set("n", "<leader>zo", "zR", { desc = "Open all folds" })
vim.keymap.set("x", "<leader>zf", "<Esc><Cmd>setlocal foldmethod=manual<CR>gvzf", {
  desc = "Create manual fold from selection",
})
