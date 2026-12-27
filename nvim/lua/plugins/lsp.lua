return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {},
        -- gopls only sends semantic colours when asked to
        gopls = { settings = { gopls = { semanticTokens = true } } },
        -- pyright has no semantic colours, so basedpyright (a fork of it) replaces it
        pyright = { enabled = false },
        basedpyright = {
          settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
        },
        vtsls = {},
        clangd = {},
        zls = {},
        -- needs the .NET SDK
        csharp_ls = { enabled = vim.fn.executable("dotnet") == 1 },
        -- Mason's download is broken, install it with: paru -S jdtls
        jdtls = { mason = false, enabled = vim.fn.executable("jdtls") == 1 },
        gleam = {},
      },
    },
  },
}
