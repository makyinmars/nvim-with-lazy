-- Reports Neovim to Rex with the Program Status Protocol (OSC 7501):
-- https://www.superlogical.com/rex/docs/build/program-status
--
-- The record (id=nvim, app=nvim) is how Rex's navigate action recognizes this
-- Neovim. It is idle with the current file as its message, working while a
-- language server reports progress for more than a moment, and cleared on
-- exit or suspend. Activity shows it with "show idle processes" on.

local M = {}

local last_sent
local progress = {} -- "client:token" -> { client_id, title, message, percentage, since }
local threshold = 800
local suspended = false

local function send(state, fields)
  local parts = { "state=" .. state, "id=nvim" }
  if state ~= "clear" then
    table.insert(parts, "app=nvim")
    if fields and fields.progress then
      table.insert(parts, "progress=" .. math.max(0, math.min(100, math.floor(fields.progress))))
    end
    if fields and fields.msg and fields.msg ~= "" then
      local msg = vim.fn.strcharpart(fields.msg:gsub("%c", " "), 0, 160)
      table.insert(parts, "msg=" .. vim.base64.encode(msg))
    end
  end
  local sequence = "\27]7501;" .. table.concat(parts, ":") .. "\27\\"
  if sequence ~= last_sent and pcall(vim.api.nvim_ui_send, sequence) then
    last_sent = sequence
  end
end

local function current_file()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" or vim.bo.buftype ~= "" then
    return vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
  end
  return vim.fn.fnamemodify(name, ":~:.")
end

local timer, scheduled_refresh
local function refresh()
  if suspended then
    return
  end
  local now = vim.uv.now()
  local oldest
  for _, item in pairs(progress) do
    if not oldest or item.since < oldest.since then
      oldest = item
    end
  end
  if oldest then
    local remaining = threshold - (now - oldest.since)
    if remaining <= 0 then
      local client = vim.lsp.get_client_by_id(oldest.client_id)
      local msg = (client and client.name or "lsp") .. ": " .. oldest.title
      send("working", { progress = oldest.percentage, msg = msg .. (oldest.message and (" " .. oldest.message) or "") })
      return
    end
    timer:start(remaining, 0, scheduled_refresh)
  end
  send("idle", { msg = current_file() })
end

-- One timer for all clients. A burst of reports must not postpone a pending update.
scheduled_refresh = vim.schedule_wrap(refresh)
local function refresh_soon(delay)
  delay = delay or 200
  if not suspended and (not timer:is_active() or timer:get_due_in() > delay) then
    timer:start(delay, 0, scheduled_refresh)
  end
end

function M.setup()
  timer = assert(vim.uv.new_timer())
  local group = vim.api.nvim_create_augroup("rex_status", { clear = true })

  vim.api.nvim_create_autocmd("LspProgress", {
    group = group,
    callback = function(ev)
      local params = ev.data and ev.data.params
      local value = params and params.value
      if not params or type(value) ~= "table" then
        return
      end
      local key = ev.data.client_id .. ":" .. tostring(params.token)
      if value.kind == "begin" then
        progress[key] = {
          client_id = ev.data.client_id,
          title = value.title or "",
          message = value.message,
          percentage = value.percentage,
          since = vim.uv.now(),
        }
        refresh_soon(threshold)
      elseif value.kind == "report" and progress[key] then
        progress[key].message = value.message or progress[key].message
        progress[key].percentage = value.percentage or progress[key].percentage
        if vim.uv.now() - progress[key].since >= threshold then
          refresh_soon()
        end
      elseif value.kind == "end" and progress[key] then
        progress[key] = nil
        refresh_soon()
      end
    end,
  })

  -- A stopped server may never send its final progress notification.
  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    callback = function(ev)
      if not next(progress) then
        return
      end
      local id = ev.data.client_id
      vim.schedule(function()
        local client = vim.lsp.get_client_by_id(id)
        if client and next(client.attached_buffers) then
          return
        end
        for key, item in pairs(progress) do
          if item.client_id == id then
            progress[key] = nil
            refresh_soon()
          end
        end
      end)
    end,
  })

  vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost", "DirChanged" }, {
    group = group,
    callback = function()
      refresh_soon()
    end,
  })

  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = group,
    callback = function()
      suspended = true
      timer:stop()
      send("clear")
    end,
  })

  vim.api.nvim_create_autocmd("VimResume", {
    group = group,
    callback = function()
      suspended = false
      last_sent = nil
      refresh()
    end,
  })

  refresh()
end

return M
