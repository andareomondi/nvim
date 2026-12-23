-- Show hidden and gitignored files (e.g. .env) in the tree and in a "find everything" picker.
return {
  {
    "nvim-tree/nvim-tree.lua",
    opts = function()
      local conf = require "nvchad.configs.nvimtree"
      conf.filters = vim.tbl_deep_extend("force", conf.filters or {}, {
        dotfiles = false,       -- show .env, .gitignore, ...
        git_ignored = false,    -- show files listed in .gitignore
      })
      return conf
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    keys = {
      {
        "<leader>fe",
        function()
          require("telescope.builtin").find_files({
            hidden = true,
            no_ignore = true,
            file_ignore_patterns = { "%.git/" },
          })
        end,
        desc = "Find every file (hidden, gitignored, .env)",
      },
    },
  },
}
