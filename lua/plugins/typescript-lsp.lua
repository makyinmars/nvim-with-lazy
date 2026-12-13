-- nvim-lspconfig runs `tsc --version` synchronously when opening a project.
-- For standard npm installs the same version is available beside the executable.
local function tsc_major(bin)
  local path = vim.uv.fs_realpath(bin)
  if not path or not path:match("/typescript/bin/tsc$") then
    return
  end
  local ok, pkg = pcall(function()
    local manifest = vim.fs.dirname(vim.fs.dirname(path)) .. "/package.json"
    return vim.json.decode(table.concat(vim.fn.readfile(manifest), "\n"))
  end)
  if ok and type(pkg) == "table" and pkg.name == "typescript" and type(pkg.version) == "string" then
    return tonumber(pkg.version:match("^%d+"))
  end
end

local function setup_tsc(_, opts)
  -- Use nvim-lspconfig's native JSX and TSX filetypes.
  opts.filetypes = nil
  local default = vim.lsp.config.tsc or {}
  local root_dir, start = default.root_dir, default.cmd
  if type(root_dir) ~= "function" or type(start) ~= "function" then
    return
  end
  local bins = {}
  local markers = { { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }, ".git" }

  opts.root_dir = function(buf, on_dir)
    -- Keep upstream resolution for Deno workspaces, wrappers and tsgo.
    if vim.fs.root(buf, { "deno.json", "deno.jsonc", "deno.lock" }) then
      return root_dir(buf, on_dir)
    end
    local root = vim.fs.root(buf, markers) or vim.fn.getcwd()
    if not bins[root] then
      for _, bin in ipairs({ root .. "/node_modules/.bin/tsc", vim.fn.exepath("tsc") }) do
        if vim.fn.executable(bin) == 1 then
          local major = tsc_major(bin)
          if not major then
            break
          end
          if major >= 7 then
            bins[root] = bin
            break
          end
        end
      end
    end
    if bins[root] then
      return on_dir(root)
    end
    return root_dir(buf, on_dir)
  end
  opts.cmd = function(dispatchers, config)
    local bin = bins[config.root_dir]
    if bin then
      return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
    end
    return start(dispatchers, config)
  end
end

return {
  "neovim/nvim-lspconfig",
  opts = function(_, opts)
    vim.list_extend(opts.inlay_hints.exclude, { "typescript", "typescriptreact" })
    opts.setup.tsc = setup_tsc
  end,
}
