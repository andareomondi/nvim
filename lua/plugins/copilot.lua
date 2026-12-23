return {
  "github/copilot.vim",
  event = "InsertEnter",
  config = function()
    vim.g.copilot_no_tab_map = true
    vim.g.copilot_assume_mapped = true
    vim.g.copilot_tab_fallback = ""
    vim.keymap.set("i", "<Tab>", function()
      local cmp = require("cmp")
      if cmp.visible() then
        cmp.confirm({ select = true })
      else
        local copilot = vim.fn["copilot#Accept"]("")
        if copilot ~= "" then
          vim.api.nvim_feedkeys(copilot, "i", true)
        else
          vim.api.nvim_feedkeys("\t", "n", false)
        end
      end
    end, { silent = true, expr = false, desc = "Copilot Accept or complete" })
    vim.keymap.set("i", "<M-]>", function()
      vim.fn["copilot#Next"]()
    end, { silent = true, desc = "Copilot Next suggestion" })
    vim.keymap.set("i", "<M-[>", function()
      vim.fn["copilot#Previous"]()
    end, { silent = true, desc = "Copilot Previous suggestion" })
    vim.keymap.set("i", "<C-]>", function()
      vim.fn["copilot#Dismiss"]()
    end, { silent = true, desc = "Copilot Dismiss suggestion" })
  end,
}
