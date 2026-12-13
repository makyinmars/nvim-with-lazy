-- Recalculate on resize so a Rex split always leaves room for the shortcuts.
local function dashboard_sections(dashboard)
  local size = dashboard:size()
  dashboard.opts.width = math.min(60, size.width)
  local keys = #dashboard.opts.preset.keys
  local show_art = size.width >= 46
    and size.height >= 18 + keys + 2
    and vim.uv.cwd() ~= nil
    and vim.fn.executable("chafa") == 1
  local rows = size.height - (show_art and 18 or 0)
  return {
    {
      section = "terminal",
      enabled = show_art,
      cmd = [[paste <(chafa ~/.config/nvim/assets/meh-user-optimized.png --format=symbols --size 35x17 --speed max 2>/dev/null) <(~/.config/nvim/assets/void.sh)]],
      height = 17,
      padding = 1,
      ttl = 86400,
    },
    { section = "keys", gap = rows >= 2 * keys + 1 and 1 or 0, padding = 1 },
    { section = "startup", enabled = size.width >= 46 and rows >= keys + 2 },
  }
end

-- Rex supports Kitty graphics, but this version of Snacks doesn't recognize it.
local function rex_images()
  local terminal = require("snacks.image.terminal")
  local envs = terminal.envs()
  for _, env in ipairs(envs) do
    if env.name == "rex" then
      return
    end
  end
  table.insert(envs, { name = "rex", env = { TERM_PROGRAM = "rex" }, supported = true, placeholders = true })
end

return {
  "folke/snacks.nvim",
  opts = {
    -- Custom dashboard with image and personal shortcuts
    dashboard = {
      preset = {
        keys = {
          { icon = "󰈞 ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = "󰈔 ", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = "󰊄 ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = "󰋚 ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          {
            icon = "󰒓 ",
            key = "c",
            desc = "Config",
            action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
          },
          { icon = "󰦛 ", key = "s", desc = "Restore Session", section = "session" },
          { icon = "󰏖 ", key = "x", desc = "Lazy Extras", action = ":LazyExtras" },
          { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
          { icon = "󰊠 ", key = "t", desc = "Rex Config", action = ":e ~/.config/rex/init.lua" },
          {
            icon = "󰑴 ",
            key = "a",
            desc = "Spaceman Config",
            action = ":e ~/Library/Application\\ Support/Spaceman/config.toml",
          },
          { icon = "󰈆 ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = { dashboard_sections },
    },

    image = vim.env.TERM_PROGRAM == "rex"
        and require("rex").active()
        and {
          config = rex_images,
          doc = { enabled = false }, -- Leave document views to MDEye.
        }
      or nil,

    -- Floating terminal preference
    terminal = {
      win = {
        position = "float",
        border = "rounded",
      },
    },

    -- Zen mode customization
    zen = {
      toggles = {
        dim = true,
        git_signs = false,
        diagnostics = false,
      },
    },

    -- Picker icons customization
    picker = {
      sources = {
        explorer = { hidden = true },
      },
      icons = {
        ui = { hidden = "󰈉 ", ignored = "󰈉 ", follow = "󰘓 " },
        git = { ignored = "󰈉 ", renamed = "󰑕 " },
        diagnostics = { Hint = "󰌵 " },
        lsp = { unavailable = "󰅜 ", enabled = "󰄴 ", disabled = "󰅖 " },
      },
    },
  },
}
