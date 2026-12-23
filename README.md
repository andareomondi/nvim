**This repo is supposed to be used as config by NvChad users!**

- The main nvchad repo (NvChad/NvChad) is used as a plugin by this repo.
- So you just import its modules , like `require "nvchad.options" , require "nvchad.mappings"`
- So you can delete the .git from this repo ( when you clone it locally ) or fork it :)

# Credits

1) Lazyvim starter https://github.com/LazyVim/starter as nvchad's starter was inspired by Lazyvim's . It made a lot of things easier!

# Editor setup (this fork)

Full keybinding reference: [docs/KEYBINDS.md](docs/KEYBINDS.md)

## New keybinds (existing ones are unchanged)
- `<leader>cf` format buffer or selection; `<leader>tf` / `<leader>tF` toggle format-on-save (global / buffer)
- `<leader>uh` toggle inlay hints; `<leader>rc` remove comments (treesitter-aware, strings are kept)
- `<C-s>` save, `<leader>qq` quit all, `<leader>p` (visual) paste without overwriting the register
- Debugger: `<F5>` start/continue, `<F10>` over, `<F11>` into, `<F12>` out, `<leader>db` breakpoint,
  `<leader>dB` conditional breakpoint, `<leader>dr` REPL, `<leader>dl` run last, `<leader>dq` stop, `<leader>du` UI

## Tools to install (optional, each feature degrades gracefully without them)
- LSP servers: `:Mason` or on PATH: lua-language-server, pyright, typescript-language-server, vscode html/css, tailwindcss-language-server, djlsp, dart, gopls, rust-analyzer, clangd, bash-language-server, json/yaml language servers
- Formatters: stylua, ruff, prettier, djlint, shfmt, goimports, rustfmt, clang-format, dart
- Debug adapters: `pip install debugpy` (Python), Dart SDK (Dart), `go install github.com/go-delve/delve/cmd/dlv@latest` (Go)
- Flutter tools load only when `flutter` is on PATH

## Tests
    nvim --headless -c "luafile tests/run_tests.lua"

The suite checks keybinds, the comment stripper, formatters, LSP server names, the big-file guard and options.
It exits non-zero on failure.
