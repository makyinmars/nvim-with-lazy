return {
  { "iamcco/markdown-preview.nvim", enabled = false },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    -- Load before filetype detection so lazy.nvim doesn't replay Markdown's
    -- ftplugin (and undo its heading maps). Keep the extra's other ft triggers.
    event = { "BufReadPre *.md,*.markdown,*.mdx", "BufNewFile *.md,*.markdown,*.mdx" },
  },
}
