# Keybindings

Leader is `<Space>`. Press `<leader>ch` to open the in-editor cheatsheet, which lists every keymap that has a description.
Buffer-local keys (LSP, Dart) only appear in buffers where that feature is active.

## Editing and files
| Key | Mode | Action |
|---|---|---|
| `;` | n | Enter command mode |
| `jk` | i | Leave insert mode |
| `<C-s>` | n, i, v | Save file |
| `<leader>qq` | n | Quit all |
| `<leader>p` | x | Paste without overwriting the register |
| `<leader>rc` | n | Remove all comments (treesitter-aware, strings are kept) |
| `<leader>cf` | n, v | Format buffer or selection |
| `<leader>tf` | n | Toggle format on save (global) |
| `<leader>tF` | n | Toggle format on save (this buffer) |
| `<leader>fe` | n | Find every file, including hidden, gitignored and `.env` |
| `<C-n>` | n | Toggle file tree (NvChad). `H` in the tree toggles dotfiles, `I` toggles gitignored files |

## Language server (buffers with an active server)
| Key | Mode | Action |
|---|---|---|
| `gd` | n | Go to definition |
| `gD` | n | Go to declaration |
| `gi` | n | Go to implementation |
| `gr` | n | Find references |
| `K` | n | Show documentation |
| `<leader>D` | n | Go to type definition |
| `<leader>ca` | n, v | Code action |
| `<leader>rn` | n | Rename symbol |
| `[d` / `]d` | n | Previous / next problem |
| `<leader>e` | n | Show the problem under the cursor |
| `<leader>uh` | n | Toggle inlay hints |
| `<C-LeftMouse>` | n | Ctrl+click to go to definition |

Hover-on-rest: after 5 seconds of no movement the documentation pops up if the server has any, and the word under the cursor is highlighted. Diagnostics appear instead when the line has a problem.

## Dart (buffers in Dart)
| Key | Mode | Action |
|---|---|---|
| `<leader>oi` | n | Organize imports |
| `<leader>fa` | n | Fix all issues (overrides the global find-all key in Dart buffers) |

## Peek and overview
| Key | Mode | Action |
|---|---|---|
| `<leader>pd` | n | Peek definition |
| `<leader>pr` | n | Peek references |
| `<leader>pi` | n | Peek implementation |
| `<leader>pc` | n | Close peek windows |
| `<leader>ut` | n | Toggle sticky scroll |
| `<leader>xx` | n | Problems (project) |
| `<leader>xX` | n | Problems (this file) |
| `<leader>xs` | n | Symbols outline |
| `<leader>xq` | n | Quickfix list |

## Debugging
| Key | Mode | Action |
|---|---|---|
| `<F5>` | n | Start or continue |
| `<F10>` | n | Step over |
| `<F11>` | n | Step into |
| `<F12>` | n | Step out |
| `<leader>db` | n | Toggle breakpoint |
| `<leader>dB` | n | Conditional breakpoint |
| `<leader>dr` | n | Toggle REPL |
| `<leader>dl` | n | Run last |
| `<leader>dq` | n | Terminate |
| `<leader>du` | n | Toggle debugger UI |

## Copilot (insert mode)
| Key | Action |
|---|---|
| `<Tab>` | Accept suggestion, or complete with cmp |
| `<M-]>` / `<M-[>` | Next / previous suggestion |
| `<C-]>` | Dismiss suggestion |

## NvChad defaults
These come from NvChad and are still active: `<leader>ff` find files, `<leader>fa` find all files (hidden and gitignored), `<leader>ch` cheatsheet, and the `<leader>w*` window and `<leader>b*` buffer keys. Run `<leader>ch` to see the full list.
