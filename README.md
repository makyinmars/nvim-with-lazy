# Maky Personal Config

A personal [LazyVim](https://www.lazyvim.org/)-based Neovim setup focused on TypeScript, Python, Markdown, AI-assisted development, and fast Git workflows.

## Highlights

- **Completion:** Blink with snippets and signature help; Noice handles hover, messages, and the command line
- **Navigation and editing:** Snacks picker/explorer, Flash, Spider subword motions, TreeSJ, Mini Surround, Mini Move, and Yanky
- **Code intelligence:** LSP support for TypeScript 7 (`tsc`), Python, JSON, Markdown, TOML, and shell/dotfiles
- **Code quality:** project-local Oxlint and Oxfmt in OXC projects, with Biome and ESLint available for other projects
- **Refactoring:** incremental rename, Tree-sitter refactors, and code-action indicators
- **Git:** Gitsigns for hunks and blame, plus CodeDiff for repository diffs and history
- **Debugging:** DAP with UI, virtual text, and Python/JavaScript adapters
- **Markdown:** in-buffer rendering with `render-markdown.nvim` and document views with MDEye
- **AI context:** Rex integration and reference-aware yanks for coding agents
- **Personal plugins:** MDEye and the Jam/YouTube Music integration

## Requirements

- Neovim 0.12+
- Git, `rg`, `fd`, `fzf`, and `lazygit`
- A Nerd Font
- Optional `chafa` for dashboard artwork. Small panes prioritize shortcuts and skip the image process.
- Language runtimes and tools for the projects you edit; Mason manages most editor tooling
- Mason installs TypeScript 7 (`tsc`) for its native language server. Project-local TypeScript 7+ takes priority; older compilers fall back to Mason's version.

Optional integrations:

- Set `YOUTUBE_API_KEY` to use the YouTube Music provider in Jam.
- The Rex integration in `lua/rex/` runs in interactive Rex panes. It uses `REX_BIN_DIR` or the `rex` CLI on `PATH` and the actions in `~/.config/rex`. Headless sessions, nested Neovim terminals and the native neorex frontend skip the pane hooks.
- Local plugins are enabled only when their directories exist:
  - `~/Development/NVIM/mdeye.nvim`
  - `~/Development/NVIM/jam.nvim`

## Installation

```sh
git clone <repository-url> ~/.config/nvim
nvim --headless "+Lazy! restore" +qa
```

Then launch Neovim normally:

```sh
nvim
```

## Notable Keymaps

`<leader>` is Space.

| Key | Action |
| --- | --- |
| `kj` / `jk` | Leave Insert mode |
| `w`, `e`, `b`, `ge` | Move by subword with Spider |
| `<leader>cj` | Split or join the code block under the cursor |
| `<leader>cJ` | Recursively split or join a code block |
| `<leader>zf` | Create a fold from a visual selection; switches the current window to manual folding |
| `<leader>cr` | Incremental LSP rename |
| `<leader>sr` | Search and replace with Grug Far |
| `<leader>gv` | Open CodeDiff for working-tree changes |
| `<leader>gV` | Open CodeDiff Git history |
| `<leader>ghs` | Stage the current Git hunk |
| `<leader>ghr` | Reset the current Git hunk |
| `<leader>me` | Toggle the MDEye Markdown view |
| `<leader>mz` | Zoom and pan the image under the MDEye preview cursor (`gz` inside the preview) |
| `<leader>y` / `<leader>Y` | Copy an `@path#L…` reference for the current line or selection, without or with code |
| `<leader>ay` | Send an `@path#L…` reference to the Rex agent |
| `<leader>aY` | Send that reference together with the code |
| `<leader>ap` | Ask the agent about the current line or Visual selection |
| `<leader>ad` | Send diagnostics |
| `<leader>as` | Send the current symbol |
| `<leader>ah` | Send the current Git hunk |
| `<leader>aq` | Send the quickfix list |
| `<leader>al` | Send the location list |
| `<leader>at` | Pick the target agent (remembered until changed) |
| `<leader>aa` | Go to the agent pane |
| `<leader>jm` | Search YouTube Music with Jam |

## Rex

- On the dashboard, `t` opens `~/.config/rex/init.lua`.
- Rex's `Leader h/j/k/l` and `Cmd+Alt+arrows` move between Neovim splits, then hand focus back to Rex at the edge.
- `Leader Shift+F` opens a file location in the running editor. It reuses a visible split in the current tab, reveals folded lines and keeps unsaved edits.
- `Leader Shift+V` launches the optional neorex frontend. Neorex manages its own panes and gets a statusline per window.
- The agent shortcuts above paste context without submitting it. Use `<leader>at` to change targets.
- Rex shows the current file when idle and reports language server work lasting at least 800 ms. Snacks handles standalone image previews in the Rex terminal.

Ordinary editor launches save the session on exit. Use `nvim -i NONE` for temporary edits or tests. This config skips session autosave with `-i NONE` or `--headless`, and manual restores still work.

Use `<leader>?` to inspect buffer-local mappings and `:LazyExtras` to review enabled LazyVim extras.

## Structure

```text
init.lua             Entry point
lua/config/          Core options, keymaps, autocmds, and lazy.nvim setup
lua/plugins/         Plugin specs and LazyVim overrides
lua/rex/             Rex integration: status, split/pane navigation, agent context
lazyvim.json         Enabled LazyVim extras
lazy-lock.json       Pinned plugin revisions
assets/              Dashboard image and helper script
```

## Maintenance

```sh
stylua .
stylua --check .
nvim --headless "+checkhealth" +qa
git diff --check
```

Use `:Lazy check` to check for updates. Automatic checks and plugin spec polling are off to reduce background work across panes. Restart Neovim after editing plugin specs. Use `:Lazy restore` for pinned versions and `:Lazy sync` to update plugins and the lockfile.

Blink loads on LSP attachment, Insert mode or command-line use. Code-action indicators refresh on normal-mode pauses. Markdown uses Marksman without starting Tailwind, and MDEye loads on its command or shortcuts. Standard npm TypeScript installs use the package version to skip a blocking compiler probe. Wrappers and Deno workspaces keep nvim-lspconfig's detection.

In OXC projects such as Cima, Oxfmt is the sole Conform formatter and Oxlint uses the repository's lint config. The Oxfmt language server and ESLint auto-formatting are disabled to avoid duplicate formatting. ESLint still provides diagnostics and code actions where configured. Outside configured Oxfmt projects, the existing formatter selection applies.

Inside Neovim, use `:Lazy` for plugin management, `:Mason` for external editor tooling, and `:checkhealth` for diagnostics.

## License

[Apache 2.0](LICENSE)
