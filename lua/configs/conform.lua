-- Formatting. Conform runs the first available formatter in each list, and falls back to LSP formatting.
-- Install the tools with :Mason, or with npm/pip/cargo/go. Missing tools are skipped without error.
local M = {}

M.formatters_by_ft = {
  lua = { "stylua" },
  python = { "ruff_format", "black" },
  javascript = { "prettier" },
  javascriptreact = { "prettier" },
  typescript = { "prettier" },
  typescriptreact = { "prettier" },
  json = { "prettier" },
  jsonc = { "prettier" },
  css = { "prettier" },
  scss = { "prettier" },
  html = { "prettier" },
  markdown = { "prettier" },
  yaml = { "prettier" },
  htmldjango = { "djlint" },
  dart = { "dart_format" },
  go = { "goimports", "gofmt" },
  rust = { "rustfmt" },
  c = { "clang_format" },
  cpp = { "clang_format" },
  sh = { "shfmt" },
  bash = { "shfmt" },
  ["_"] = { "trim_whitespace" },
}

-- Format on save is ON by default. Toggle globally with <leader>tf, or per buffer with <leader>tF.
-- Files flagged as "bigfile" (see autocmds.lua) are never auto-formatted.
M.format_on_save = function(bufnr)
  if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat or vim.b[bufnr].bigfile then
    return nil
  end
  return { timeout_ms = 1500, lsp_format = "fallback" }
end

return M
