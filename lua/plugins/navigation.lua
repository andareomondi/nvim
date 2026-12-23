-- Navigation and code overview: breadcrumbs, peek definition, sticky scroll, problems panel.
return {
  -- Breadcrumbs (file > class > function) at the top of the window, from LSP symbols.
  {
    "utilyre/barbecue.nvim",
    name = "barbecue",
    version = "*",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "SmiteshP/nvim-navic", "nvim-tree/nvim-web-devicons" },
    opts = {
      attach_navic = true,
      show_modified = true,
    },
  },
  {
    "SmiteshP/nvim-navic",
    lazy = true,
    opts = { highlight = true, lsp = { auto_attach = true } },
  },

  -- Peek the definition or references in a floating window without leaving the file.
  {
    "rmagatti/goto-preview",
    keys = {
      { "<leader>pd", function() require("goto-preview").goto_preview_definition() end, desc = "Peek definition" },
      { "<leader>pr", function() require("goto-preview").goto_preview_references() end, desc = "Peek references" },
      { "<leader>pi", function() require("goto-preview").goto_preview_implementation() end, desc = "Peek implementation" },
      { "<leader>pc", function() require("goto-preview").close_all_win() end, desc = "Close peek windows" },
    },
    opts = { default_mappings = false, width = 100, height = 20, border = "rounded" },
  },

  -- Sticky scroll: keeps the enclosing function or class header visible while scrolling.
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      { "<leader>ut", function() require("treesitter-context").toggle() end, desc = "Toggle sticky scroll" },
    },
    opts = { max_lines = 3, mode = "cursor" },
  },

  -- Problems panel: all diagnostics for the project or the current buffer.
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Problems (project)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Problems (this file)" },
      { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols outline" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
    },
    opts = {},
  },
}
