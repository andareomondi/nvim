require "nvchad.autocmds"

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Big files (>1 MB): skip syntax, treesitter, folding, swap/undo and LSP to keep the editor fast.
local BIG = 1024 * 1024
autocmd("BufReadPre", {
  group = augroup,
  callback = function(ev)
    local st = vim.uv.fs_stat(ev.match)
    if st and st.size > BIG then
      vim.b[ev.buf].bigfile = true
      vim.opt_local.swapfile = false
      vim.opt_local.undofile = false
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.foldexpr = ""
    end
  end,
})
autocmd("BufReadPost", {
  group = augroup,
  callback = function(ev)
    if vim.b[ev.buf].bigfile then
      vim.bo[ev.buf].syntax = "off"
      pcall(vim.treesitter.stop, ev.buf)
      vim.notify("Big file: LSP, formatting and treesitter disabled for speed", vim.log.levels.INFO)
    end
  end,
})

-- Reopen files at the last cursor position.
autocmd("BufReadPost", {
  group = augroup,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lines = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Like VS Code's hover-on-rest: after a short pause, show the diagnostic under the cursor if there is one,
-- otherwise the symbol's documentation from the language server. Never steals focus.
autocmd("CursorHold", {
  group = augroup,
  callback = function(ev)
    if vim.b[ev.buf].bigfile or vim.fn.mode() ~= "n" then return end
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    if #vim.diagnostic.get(ev.buf, { lnum = row }) > 0 then
      vim.diagnostic.open_float(nil, { focus = false, scope = "cursor" })
    elseif #vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/hover" }) > 0 then
      -- Ask the server first and only open the popup when it has something to say.
      local buf, win = ev.buf, vim.api.nvim_get_current_win()
      local clients = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/hover" })
      local params = vim.lsp.util.make_position_params(win, clients[1].offset_encoding)
      vim.lsp.buf_request(buf, "textDocument/hover", params, function(err, result)
        if err or not result or not result.contents then return end
        if vim.api.nvim_get_current_buf() ~= buf or vim.fn.mode() ~= "n" then return end
        local lines = vim.lsp.util.convert_input_to_markdown_lines(result.contents)
        lines = vim.tbl_filter(function(l) return vim.trim(l) ~= "" end, lines)
        if #lines == 0 then return end
        vim.lsp.util.open_floating_preview(lines, "markdown", { focusable = false, border = "rounded" })
      end)
    end
  end,
})

-- Create missing parent directories when saving.
autocmd("BufWritePre", {
  group = augroup,
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then return end
    local dir = vim.fn.fnamemodify(ev.match, ":p:h")
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, "p")
    end
  end,
})
