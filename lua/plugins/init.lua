return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end, mode = { "n", "v" }, desc = "Format buffer / selection" },
    },
    opts = function()
      local conf = require "configs.conform"
      return {
        formatters_by_ft = conf.formatters_by_ft,
        format_on_save = conf.format_on_save,
      }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Treesitter (nvim-treesitter `main` branch API: setup/install, highlighting via vim.treesitter).
  -- The old `ensure_installed`/`highlight` opts are ignored by this branch, so they are handled here.
  {
    "nvim-treesitter/nvim-treesitter",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSInstall", "TSUpdate", "TSModuleInfo" },
    build = ":TSUpdate",
    config = function()
      local ts = require "nvim-treesitter"
      ts.setup({})

      local langs = {
        "lua", "luadoc", "vim", "vimdoc", "query", "markdown", "markdown_inline",
        "python", "javascript", "typescript", "tsx", "html", "css", "json", "yaml", "toml",
        "dart", "go", "rust", "c", "cpp", "bash", "htmldjango",
      }
      -- Install missing parsers in the background; already-installed ones are skipped.
      vim.schedule(function()
        pcall(ts.install, langs)
      end)

      -- Highlight and indent with the parser when one is available; skip on big files.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          if vim.b[ev.buf].bigfile then return end
          if pcall(vim.treesitter.start, ev.buf) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  { import = "plugins.dap" },
  { import = "plugins.image" },
  { import = "plugins.navigation" },
  { import = "plugins.files" },
  {
    "dart-lang/dart-vim-plugin"
  },
  {
    "Neevash/awesome-flutter-snippets"
  },
  { "iamcco/markdown-preview.nvim", ft = "markdown" },
  { "lukas-reineke/indent-blankline.nvim" },
  {
    "mellow-theme/mellow.nvim"
  },
  {
    "rose-pine/neovim"
  },
}
