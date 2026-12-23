require "nvchad.options"

local o = vim.o
o.cursorlineopt = "both"
o.relativenumber = true
o.scrolloff = 10

o.mouse = "a"
o.clipboard = "unnamedplus"

-- Editing
o.undofile = true
o.undolevels = 10000
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.confirm = true
o.inccommand = "split"

-- Responsiveness
o.updatetime = 5000 -- hover, word highlight and diagnostic popups wait 5s after the cursor stops
o.timeoutlen = 400

-- Folding by syntax tree (falls back to manual on big files, see autocmds.lua)
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99
o.foldenable = true

-- Startup: nothing here uses these providers
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
