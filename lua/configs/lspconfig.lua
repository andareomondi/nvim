require("nvchad.configs.lspconfig").defaults()

-- Keymaps attached to every buffer that gets an LSP client.
-- Existing bindings are kept exactly as they were; new ones are additive.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local function o(desc) return { buffer = args.buf, silent = true, desc = desc } end
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    -- Big files: detach LSP, it costs far more than it helps there.
    if vim.b[args.buf].bigfile then
      -- Detach after this LspAttach handler returns; detaching inside it trips Neovim's change tracking.
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(args.buf) then
          pcall(vim.lsp.buf_detach_client, args.buf, args.data.client_id)
        end
      end)
      return
    end

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, o("LSP Go to definition"))
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, o("LSP Go to declaration"))
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, o("LSP Go to implementation"))
    vim.keymap.set("n", "gr", vim.lsp.buf.references, o("LSP Find references"))

    vim.keymap.set("n", "K", vim.lsp.buf.hover, o("LSP Show documentation"))
    vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, o("LSP Go to type definition"))

    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, o("LSP Code action"))
    vim.keymap.set("v", "<leader>ca", vim.lsp.buf.code_action, o("LSP Code action on selection"))
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, o("LSP Rename symbol"))

    vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, o("LSP Previous problem"))
    vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, o("LSP Next problem"))
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, o("LSP Show problem here"))

    -- Ctrl+click goes to definition, like VS Code.
    vim.keymap.set("n", "<C-LeftMouse>", "<LeftMouse><cmd>lua vim.lsp.buf.definition()<CR>",
      { buffer = args.buf, silent = true, desc = "Go to definition (Ctrl+click)" })

    -- Highlight other occurrences of the word under the cursor, like VS Code.
    if client and client:supports_method("textDocument/documentHighlight") then
      local hl = vim.api.nvim_create_augroup("LspWordHighlight" .. args.buf, { clear = true })
      vim.api.nvim_create_autocmd("CursorHold", {
        group = hl, buffer = args.buf, callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd("CursorMoved", {
        group = hl, buffer = args.buf, callback = vim.lsp.buf.clear_references,
      })
    end

    -- New: inlay hints toggle (<leader>uh), when the server supports them.
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
      vim.keymap.set("n", "<leader>uh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = args.buf }), { bufnr = args.buf })
      end, o("LSP Toggle inlay hints"))
    end
  end,
})

-- Dart: custom config kept from the original setup.
vim.lsp.config.dartls = {
  cmd = { "dart", "language-server", "--protocol=lsp" },
  filetypes = { "dart" },
  root_markers = { "pubspec.yaml", ".git" },
  init_options = {
    closingLabels = true,
    flutterOutline = true,
    onlyAnalyzeProjectsWithOpenFiles = false,
    outline = true,
    suggestFromUnimportedLibraries = true,
  },
  settings = {
    dart = {
      analysisExcludedFolders = {
        vim.fn.expand("$HOME/.pub-cache"),
        vim.fn.expand("$HOME/flutter"),
      },
      updateImportsOnRename = true,
      completeFunctionCalls = true,
      showTodos = true,
      enableSnippets = true,
      enableSdkFormatter = true,
    },
  },
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = "dart",
  callback = function()
    local opts = { buffer = true, silent = true }

    vim.keymap.set("n", "<leader>oi", function()
      vim.lsp.buf.code_action({
        context = { only = { "source.organizeImports" } },
        apply = true,
      })
    end, vim.tbl_extend("force", opts, { desc = "Dart Organize imports" }))

    vim.keymap.set("n", "<leader>fa", function()
      vim.lsp.buf.code_action({
        context = { only = { "source.fixAll" } },
        apply = true,
      })
    end, vim.tbl_extend("force", opts, { desc = "Dart Fix all issues" }))
  end,
})

-- Server names are nvim-lspconfig names (see `:h lspconfig-all`), NOT Mason package names.
-- Install the binaries with :Mason (or put them on PATH). Missing binaries are skipped silently.
local servers = {
  "lua_ls",          -- lua-language-server
  "pyright",         -- python (types, imports)
  "ts_ls",           -- javascript / typescript (typescript-language-server)
  "html",
  "cssls",
  "tailwindcss",     -- tailwindcss-language-server
  "djlsp",           -- django template language server
  "dartls",          -- dart (also used by flutter-tools)
  "gopls",           -- go
  "rust_analyzer",   -- rust
  "clangd",          -- c / c++
  "bashls",          -- bash / sh
  "jsonls",          -- json
  "yamlls",          -- yaml
}
vim.lsp.enable(servers)
