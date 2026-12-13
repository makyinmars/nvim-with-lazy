local M = {}

function M.format(file, first, last)
  local ref = string.format("@%s#L%d", file, first)
  return first == last and ref or ref .. "-L" .. last
end

function M.copy(with_code)
  local file = vim.fn.expand("%:~:.")
  if file == "" then
    return vim.notify("This buffer has no file", vim.log.levels.WARN)
  end

  -- A normal yank preserves TextYankPost and the selection in Yanky's history.
  vim.cmd.normal({ vim.fn.mode() == "n" and "yy" or "y", bang = true })
  local first, last = vim.fn.line("'["), vim.fn.line("']")
  local ref = M.format(file, first, last)
  local text = ref
  if with_code then
    text = text .. "\n" .. table.concat(vim.api.nvim_buf_get_lines(0, first - 1, last, false), "\n")
  end
  vim.fn.setreg("+", text)
  vim.fn.setreg("*", text)
  vim.notify("Copied " .. ref)
end

return M
