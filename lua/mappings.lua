require "nvchad.mappings"


local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")


vim.keymap.set("n", "<leader>rc", function()
  local ft_patterns = {
    lua = "%s*%-%-.*$",
    python = "%s*#.*$",
    javascript = "%s*//.*$",
    typescript = "%s*//.*$",
    typescriptreact = "%s*//.*$",
    dart = "%s*//.*$",
  }

  local ft = vim.bo.filetype
  local pattern = ft_patterns[ft]
  if not pattern then
    vim.notify("No comment pattern for filetype: " .. ft, vim.log.levels.WARN)
    return
  end

  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local result = {}

  for _, line in ipairs(lines) do
    local stripped = line:gsub(pattern, "")
    if stripped:match("^%s*$") then
    else
      table.insert(result, stripped)
    end
  end

  vim.api.nvim_buf_set_lines(0, 0, -1, false, result)
end, { desc = "Remove all comments" })
