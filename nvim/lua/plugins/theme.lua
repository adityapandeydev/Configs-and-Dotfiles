-- My own theme: https://github.com/adityapandeydev/best-themes
-- The other variant is "best-catppuccin-mocha-tailored".
return {
  {
    "adityapandeydev/best-themes",
    name = "best-themes",
    lazy = false,
    priority = 1000,
    -- The Neovim plugin lives in a subfolder of the repo
    init = function(plugin)
      vim.opt.rtp:prepend(plugin.dir .. "/neovim")
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "best-tokyo-night-tailored" },
  },
}
