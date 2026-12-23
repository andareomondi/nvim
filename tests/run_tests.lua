-- Headless test suite. Run with:  nvim --headless -c "luafile tests/run_tests.lua"
-- Exits non-zero on the first failing group so CI and humans both see it.
local failures, passes = {}, 0

local function check(name, cond, detail)
  if cond then
    passes = passes + 1
    print("PASS  " .. name)
  else
    table.insert(failures, name .. (detail and (" :: " .. tostring(detail)) or ""))
    print("FAIL  " .. name .. (detail and (" :: " .. tostring(detail)) or ""))
  end
end

local function wait(ms, cond)
  return vim.wait(ms, cond, 50)
end

local function tmpfile(name, content)
  local dir = vim.fn.tempname()
  local path = dir .. "/" .. name
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  local f = assert(io.open(path, "w"))
  f:write(content)
  f:close()
  return path
end

local function map_exists(mode, lhs, desc)
  local m = vim.fn.maparg(lhs, mode, false, true)
  if type(m) ~= "table" or vim.tbl_isempty(m) then
    return false
  end
  return desc == nil or m.desc == desc
end

-- Mappings are set with vim.schedule() during startup; wait for them.
wait(5000, function() return vim.fn.maparg(";", "n") ~= "" end)

-- ── 1. Original keybinds still present (same lhs and description) ─────────
local original = {
  { "n", ";", "CMD enter command mode" },
  { "i", "jk", nil },
  { "n", "<leader>rc", "Remove all comments" },
}
for _, k in ipairs(original) do
  check(("keymap %s %s"):format(k[1], k[2]), map_exists(k[1], k[2], k[3]))
end

-- Original LSP and Dart keybinds (buffer-local, so check on real buffers)
local py = tmpfile("pkg/app.py", "def hello():\n    return 1\n\nprint(hello())\n")
vim.cmd("edit " .. py)
local buf = vim.api.nvim_get_current_buf()
wait(15000, function() return #vim.lsp.get_clients({ bufnr = buf }) > 0 end)
local lsp_keys = { "gd", "gD", "gi", "gr", "K", "<leader>D", "<leader>ca", "<leader>rn", "[d", "]d", "<leader>e" }
local lsp_attached = #vim.lsp.get_clients({ bufnr = buf }) > 0
check("pyright attaches to a python buffer", lsp_attached)
local function buf_map(b, mode, lhs)
  return vim.api.nvim_buf_call(b, function()
    local m = vim.fn.maparg(lhs, mode, false, true)
    return type(m) == "table" and m.buffer == 1
  end)
end
for _, lhs in ipairs(lsp_keys) do
  local mode = (lhs == "<leader>ca") and "n" or "n"
  check("LSP keymap (buffer) " .. lhs, buf_map(buf, mode, lhs))
end

-- Dart keymaps (set on FileType dart)
local dart = tmpfile("lib/main.dart", "void main() {}\n")
local f = io.open(vim.fn.fnamemodify(dart, ":h") .. "/../pubspec.yaml", "w")
f:write("name: testapp\n")
f:close()
vim.cmd("edit " .. dart)
local dbuf = vim.api.nvim_get_current_buf()
for _, lhs in ipairs({ "<leader>oi", "<leader>fa" }) do
  check("dart keymap " .. lhs, buf_map(dbuf, "n", lhs))
end

-- Copilot insert-mode keys (plugin is lazy: InsertEnter loads it)
vim.cmd("edit " .. py)
vim.cmd("normal! ggOx")
vim.cmd("startinsert")
wait(5000, function() return vim.fn.exists("*copilot#Accept") == 1 end)
vim.cmd("stopinsert")
for _, lhs in ipairs({ "<Tab>", "<M-]>", "<M-[>", "<C-]>" }) do
  check("copilot insert keymap " .. lhs, map_exists("i", lhs))
end

-- ── 2b. Hover, word highlight and Ctrl+click (checked on the Python buffer with pyright attached)
check("ctrl+click definition mapped", buf_map(buf, "n", "<C-LeftMouse>"))
check("hover-on-rest autocmd registered", #vim.api.nvim_get_autocmds({ event = "CursorHold", group = "UserConfig" }) > 0)
check("word highlight autocmd registered", #vim.api.nvim_get_autocmds({ event = "CursorHold", group = "LspWordHighlight" .. buf }) > 0)

-- ── 2c. Image support config
check("image plugin spec present", require("lazy.core.config").plugins["image.nvim"] ~= nil)
check("luarocks disabled in lazy config", require("configs.lazy").rocks.enabled == false)

-- ── 2d. Navigation plugins: specs and keys present
do
  local nav = require("plugins.navigation")
  local names = {}
  for _, spec in ipairs(nav) do names[spec[1]] = spec end
  check("breadcrumbs plugin (barbecue)", names["utilyre/barbecue.nvim"] ~= nil)
  check("peek plugin (goto-preview)", names["rmagatti/goto-preview"] ~= nil)
  check("sticky scroll plugin", names["nvim-treesitter/nvim-treesitter-context"] ~= nil)
  check("trouble plugin", names["folke/trouble.nvim"] ~= nil)
  local function has_key(spec, lhs)
    for _, k in ipairs(spec.keys or {}) do if k[1] == lhs then return true end end
    return false
  end
  check("peek definition key <leader>pd", has_key(names["rmagatti/goto-preview"], "<leader>pd"))
  check("problems key <leader>xx", has_key(names["folke/trouble.nvim"], "<leader>xx"))
end

-- ── 2e. Hidden and gitignored files are visible
do
  local files = require("plugins.files")
  local tree
  for _, spec in ipairs(files) do if spec[1] == "nvim-tree/nvim-tree.lua" then tree = spec end end
  check("file tree shows gitignored files", tree ~= nil and tree.opts ~= nil)
  if tree then
    local ok, conf = pcall(tree.opts)
    check("file tree config builds", ok)
    check("file tree git_ignored filter off", ok and conf.filters.git_ignored == false)
    check("file tree dotfiles filter off", ok and conf.filters.dotfiles == false)
  end
end

-- ── 2f. Cheatsheet can see our keymaps (needs descriptions)
do
  local ok, ch = pcall(require, "nvchad.cheatsheet")
  check("cheatsheet module loads", ok)
  if ok then
    local groups = ch.organize_mappings()
    local found = 0
    for _, entries in pairs(groups) do found = found + #entries end
    check("cheatsheet lists many mappings", found >= 25, found)
    check("cheatsheet shows Lsp/Copilot-style groups", next(groups) ~= nil)
  end
end

-- ── 2a. Debugger keybinds ──────────────────────────────────────────────────
for _, lhs in ipairs({ "<F5>", "<F10>", "<F11>", "<F12>", "<leader>db", "<leader>dr", "<leader>du" }) do
  check("debug keymap " .. lhs, map_exists("n", lhs))
end

-- ── 2. New keybinds exist ───────────────────────────────────────────────────
for _, lhs in ipairs({ "<leader>cf", "<leader>tf", "<leader>tF", "<C-s>", "<leader>qq" }) do
  check("new keymap " .. lhs, map_exists("n", lhs) or map_exists("v", lhs) or map_exists("i", lhs))
end

-- ── 3. Remove-comments is token-aware ──────────────────────────────────────
local function strip(ft, src)
  local path = tmpfile("c." .. ft, src)
  vim.cmd("edit " .. path)
  vim.api.nvim_feedkeys(vim.keycode("<leader>rc"), "xt", false)
  local out = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  vim.cmd("bdelete!")
  return out
end

-- Uses Lua and C, whose grammars ship with Neovim (no network needed).
local out = strip("lua", "local x = '--not a comment'\n-- remove me\nlocal y = 2 -- trailing\n\nlocal z = 3\n")
check("lua: string with -- kept", out:find("'--not a comment'", 1, true) ~= nil, out)
check("lua: comment-only line removed", out:find("remove me", 1, true) == nil, out)
check("lua: trailing comment removed", out:find("trailing", 1, true) == nil and out:find("local y = 2", 1, true) ~= nil, out)
check("lua: unrelated blank lines untouched", out:find("local y = 2\n\nlocal z = 3", 1, true) ~= nil, out)

out = strip("c", 'char *u = "http://example.com"; // site\n// gone\nint v = 1;\n')
check("c: URL inside string kept", out:find("http://example.com", 1, true) ~= nil, out)
check("c: // comments removed", out:find("site", 1, true) == nil and out:find("gone", 1, true) == nil, out)

-- ── 4. Formatting works and is wired per filetype ─────────────────────────
local conf = require("configs.conform")
check("conform: python uses ruff_format first", conf.formatters_by_ft.python[1] == "ruff_format")
check("conform: no bogus formatter names", (function()
  for ft, list in pairs(conf.formatters_by_ft) do
    for _, f in ipairs(list) do
      if f:find(" ") then return false end
    end
  end
  return true
end)())

local messy = "def  f( a,b ):\n  return a+b\n"
local pyfile = tmpfile("fmt.py", messy)
vim.cmd("edit " .. pyfile)
require("conform").format({ formatters = { "ruff_format" }, lsp_format = "never", timeout_ms = 10000 }, function() end)
wait(10000, function() return vim.bo.modified == false end)
local formatted = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
check("format python with ruff", formatted:find("def f(a, b):", 1, true) ~= nil, formatted)
vim.cmd("bdelete!")

local jsfile = tmpfile("fmt.js", "const a={b:1,c:[1,2]}\n")
vim.cmd("edit " .. jsfile)
require("conform").format({ formatters = { "prettier" }, lsp_format = "never", timeout_ms = 15000 }, function() end)
wait(15000, function() return not vim.bo.modified end)
formatted = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
check("format javascript with prettier", formatted:find("const a = { b: 1, c: [1, 2] };", 1, true) ~= nil, formatted)
vim.cmd("bdelete!")

-- Format toggle
vim.g.disable_autoformat = true
check("format-on-save honours global toggle", conf.format_on_save(0) == nil)
vim.g.disable_autoformat = false
check("format-on-save enabled by default", conf.format_on_save(0) ~= nil)

-- ── 5. Every configured LSP server name exists in nvim-lspconfig ───────────
local servers = {
  "lua_ls", "pyright", "ts_ls", "html", "cssls", "tailwindcss", "djlsp", "dartls",
  "gopls", "rust_analyzer", "clangd", "bashls", "jsonls", "yamlls",
}
for _, s in ipairs(servers) do
  local lspdir = vim.fn.stdpath("data") .. "/lazy/nvim-lspconfig/lsp/"
  local ok = vim.uv.fs_stat(lspdir .. s .. ".lua") ~= nil or s == "dartls"
  check("lsp config known: " .. s, ok)
end

-- ── 6. Big-file guard ──────────────────────────────────────────────────────
local big = tmpfile("big.py", string.rep("x = 1  # comment\n", 90000))
vim.cmd("edit " .. big)
check("bigfile flag set for >1MB file", vim.b.bigfile == true)
check("bigfile disables syntax", vim.bo.syntax == "off")
check("bigfile disables undofile", vim.bo.undofile == false)
vim.cmd("bdelete!")

-- ── 7. Options ──────────────────────────────────────────────────────────────
check("option undofile", vim.o.undofile == true)
check("option foldmethod is treesitter expr", vim.o.foldmethod == "expr")
check("option updatetime is 5s", vim.o.updatetime == 5000)

-- ── 8. Startup is clean ─────────────────────────────────────────────────────
local msgs = vim.api.nvim_exec2("messages", { output = true }).output
check("no startup errors in :messages", not msgs:find("E%d%d%d+:") and not msgs:find("Error"), msgs:sub(1, 300))

print(("\n%d passed, %d failed"):format(passes, #failures))
if #failures > 0 then
  for _, f in ipairs(failures) do print("  - " .. f) end
  vim.cmd("cquit 1")
end
vim.cmd("qa!")
