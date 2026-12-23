return {
  {
    "akinsho/flutter-tools.nvim",
    ft = "dart",
    -- Only load with a Flutter SDK on PATH; otherwise it errors on every .dart buffer.
    cond = function() return vim.fn.executable("flutter") == 1 end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim",
    },
    opts = {
      ui = {
        border = "rounded",
        notification_style = "native",
      },
      decorations = {
        statusline = {
          app_version = true,
          device = true,
          project_config = true,
        },
      },
      widget_guides = {
        enabled = true,
      },
      closing_tags = {
        highlight = "Comment",
        prefix = "// ",
        enabled = true,
      },
      dev_log = {
        enabled = true,
        notify_errors = true,
        open_cmd = "tabedit",
      },
      lsp = {
        use_dart_lsp = false,
        settings = {
          showTodos = true,
          completeFunctionCalls = true,
          renameFilesWithClasses = "prompt",
          enableSnippets = true,
          updateImportsOnRename = true,
        },
      },
    },
  },

  {
    "stevearc/dressing.nvim",
    event = "VeryLazy",
    opts = {
      input = {
        enabled = true,
        default_prompt = "➤ ",
        win_options = { winblend = 0 },
      },
      select = {
        enabled = true,
        backend = { "telescope", "builtin" },
        builtin = {
          win_options = { winblend = 0 },
        },
      },
    },
  },

  {
    "L3MON4D3/LuaSnip",
    opts = function(_, opts)
      local ls = require("luasnip")
      local s = ls.snippet
      local t = ls.text_node
      local i = ls.insert_node

      ls.add_snippets("dart", {
        s("stless", {
          t("class "), i(1, "WidgetName"), t({ " extends StatelessWidget {",
            "  const " }), i(2, "WidgetName"), t({ "({super.key});",
            "",
            "  @override",
            "  Widget build(BuildContext context) {",
            "    return " }), i(0, "Container()"), t({ ";",
            "  }",
            "}" }),
        }),

        s("stful", {
          t("class "), i(1, "WidgetName"), t({ " extends StatefulWidget {",
            "  const " }), i(2, "WidgetName"), t({ "({super.key});",
            "",
            "  @override",
            "  State<" }), i(3, "WidgetName"), t({ "> createState() => _" }), i(4, "WidgetName"), t({ "State();",
            "}",
            "",
            "class _" }), i(5, "WidgetName"), t({ "State extends State<" }), i(6, "WidgetName"), t({ "> {",
            "  @override",
            "  Widget build(BuildContext context) {",
            "    return " }), i(0, "Container()"), t({ ";",
            "  }",
            "}" }),
        }),
      })

      return opts
    end,
  },
}
