-- Debugging. Adapters: Python (debugpy), Dart/Flutter (dart debug_adapter), Go (delve).
-- Install the adapters yourself: `pip install debugpy`, `dart` SDK, `go install github.com/go-delve/delve/cmd/dlv@latest`.
-- Missing adapters are simply unavailable; nothing else breaks.
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: start / continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
      { "<leader>dB", function()
          vim.ui.input({ prompt = "Breakpoint condition: " }, function(cond)
            if cond and cond ~= "" then require("dap").set_breakpoint(cond) end
          end)
        end, desc = "Debug: conditional breakpoint" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Debug: toggle REPL" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Debug: run last" },
      { "<leader>dq", function() require("dap").terminate() end, desc = "Debug: terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: toggle UI" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      require("nvim-dap-virtual-text").setup({ commented = true })
      dapui.setup()
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

      -- Python
      dap.adapters.python = {
        type = "executable",
        command = "python3",
        args = { "-m", "debugpy.adapter" },
      }
      dap.configurations.python = {
        { type = "python", request = "launch", name = "Launch file", program = "${file}", pythonPath = "python3" },
      }

      -- Dart / Flutter
      dap.adapters.dart = {
        type = "executable",
        command = "dart",
        args = { "debug_adapter" },
      }
      dap.configurations.dart = {
        { type = "dart", request = "launch", name = "Launch Dart", program = "${workspaceFolder}/lib/main.dart" },
        { type = "dart", request = "launch", name = "Launch current file", program = "${file}" },
      }

      -- Go (delve)
      dap.adapters.delve = function(callback, config)
        callback({
          type = "server",
          port = "${port}",
          executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
        })
      end
      dap.configurations.go = {
        { type = "delve", name = "Debug package", request = "launch", program = "${file}" },
      }
    end,
  },
}
