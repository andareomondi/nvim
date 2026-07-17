return {
  {
    "stevearc/conform.nvim",
    event = 'BufWritePre',
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  {
    "akinsho/flutter-tools.nvim"
  },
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
