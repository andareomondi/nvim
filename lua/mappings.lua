require "nvchad.mappings"

local map = vim.keymap.set

-- ── Original keybinds (unchanged) ──────────────────────────────────────────
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>", { desc = "Editor leave insert mode with jk" })

-- <leader>rc: remove comments. Uses the parser, so "#" or "//" inside strings and URLs are kept.
map("n", "<leader>rc", function()
  require("configs.comments").strip_buffer(0)
end, { desc = "Remove all comments" })

-- ── New keybinds (additive) ────────────────────────────────────────────────
-- Formatting
map("n", "<leader>tf", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Format on save: " .. (vim.g.disable_autoformat and "OFF" or "ON"))
end, { desc = "Toggle format on save (global)" })
map("n", "<leader>tF", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify("Format on save (buffer): " .. (vim.b.disable_autoformat and "OFF" or "ON"))
end, { desc = "Toggle format on save (buffer)" })

-- Windows and buffers
map("n", "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
map({ "i", "v" }, "<C-s>", "<Esc><cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>qq", "<cmd>qa<CR>", { desc = "Quit all" })

-- Paste over a selection without losing the register
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })
