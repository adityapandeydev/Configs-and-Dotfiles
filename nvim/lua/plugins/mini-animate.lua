return {
  {
    "echasnovski/mini.animate",
    event = "VeryLazy",
    opts = function()
      -- don't use animate when scrolling with the mouse
      local mouse_scrolled = false
      vim.api.nvim_create_autocmd({ "ScrollWheelDown", "ScrollWheelUp" }, {
        group = vim.api.nvim_create_augroup("mini_animate_mouse_scroll", {}),
        callback = function()
          mouse_scrolled = true
        end,
      })
      vim.api.nvim_create_autocmd("CursorMoved", {
        group = vim.api.nvim_create_augroup("mini_animate_mouse_scroll_reset", {}),
        callback = function()
          vim.defer_fn(function()
            mouse_scrolled = false
          end, 50)
        end,
      })

      local animate = require("mini.animate")
      return {
        resize = {
          timing = animate.gen_timing.linear({ duration = 50, unit = "step" }),
        },
        scroll = {
          timing = animate.gen_timing.linear({ duration = 150, unit = "total" }),
          subscroll = animate.gen_subscroll.equal({
            predicate = function(total_scroll)
              if mouse_scrolled then
                return false
              end
              return total_scroll > 1
            end,
          }),
        },
        cursor = {
          timing = animate.gen_timing.linear({ duration = 80, unit = "total" }),
        },
      }
    end,
  },
}
