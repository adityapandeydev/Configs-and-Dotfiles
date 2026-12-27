return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, {
          "rust",
          "go",
          "python",
          "javascript",
          "typescript",
          "tsx",
          "c",
          "cpp",
          "c_sharp",
          "java",
          "zig",
          "gleam",
          "json",
          "toml",
          "yaml",
          "markdown",
          "lua",
          "vim",
          "vimdoc",
        })
      end
      opts.highlight = opts.highlight or {}
      opts.highlight.enable = true
    end,
  },
}
