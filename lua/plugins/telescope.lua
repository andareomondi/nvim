return {
  "nvim-telescope/telescope.nvim",
  opts = function()
    local conf = require("nvchad.configs.telescope")

    conf.defaults = vim.tbl_deep_extend("force", conf.defaults or {}, {

      -- Prompt
      prompt_prefix = "   ",
      selection_caret = " ",
      entry_prefix = "  ",

      -- Layout
      layout_strategy = "horizontal",  -- or "vertical", "flex", "cursor", "center"
      layout_config = {
        horizontal = {
          prompt_position = "top",     -- or "bottom"
          preview_width = 0.55,        -- preview takes 55% of width
          results_width = 0.45,
        },
        vertical = {
          mirror = false,
        },
        width = 0.85,                  -- telescope window takes 85% of screen
        height = 0.80,
        preview_cutoff = 120,          -- disable preview if terminal < 120 cols
      },

      -- Borders
      borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },

      -- Sorting
      sorting_strategy = "ascending",  -- results go top-down (pairs well with prompt on top)

      -- Ignored files (keeping your existing filter)
      file_ignore_patterns = {
        "%.git/",
        "node_modules/",
        "%.next/",
        "__pycache__/",
        "dist/",
        "build/",
        "%.lock",
      },
    })

    return conf
  end,
}
