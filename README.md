# nvim.min

A small Neovim config built on Neovim's own plugin manager (`vim.pack`).

- **Languages:** Lua, Python, C/C++, Odin, Go, Rust, Bash, JS/TS (React/Solid),
  Svelte, JSON, TOML, Typst — LSP, treesitter highlighting/indent/folds and
  format on save.
- **Plugins:** mini.pick (+ mini.extra), mini.pairs, mini.diff, mini.ai, oil,
  which-key, blink.cmp, conform, mason, nvim-treesitter,
  [shackle.nvim](https://github.com/superarsenic/shackle.nvim).
- Custom statusline, typst live preview in the browser.

Requires **Neovim 0.13+**.

## Install

```sh
git clone https://github.com/superarsenic/nvim.min ~/.config/nvim
~/.config/nvim/bootstrap.sh
```

`bootstrap.sh` checks for the system tools the config needs, then installs
the plugins, the language servers/formatters (mason) and the treesitter
parsers, and reports anything that failed. Run it again any time to update
everything.

| | |
|---|---|
| `./bootstrap.sh` | check system tools, then install / update everything in Neovim |
| `./bootstrap.sh --install` | also install missing system tools (pacman on Arch/CachyOS, rustup for Rust tools) |
| `./bootstrap.sh --check` | only check system tools |

Inside Neovim, `:checkhealth config` runs the same checks and says how to fix
what's missing. The dependency list lives in `lua/config/deps.lua`.

Without the script, starting `nvim` also installs everything, in the
background; treesitter parsers are built once mason has installed the
tree-sitter CLI.

### Versions

Everything tracks the newest version: the plugin lock file
(`nvim-pack-lock.json`) is not kept in git, and mason installs the latest
release of each tool. Exceptions: blink.cmp follows its `1.*` releases (they
come with a prebuilt fuzzy matcher), and treesitter parsers follow the
revisions nvim-treesitter lists.

`:Update` updates mason tools and parsers, then shows the plugin changes
(`:w` to apply, `:q` to cancel); `:Update!` applies them without asking.

### System tools

Required: `git`, `curl`, `unzip`, `tar`, `gzip`, a C compiler, `node`/`npm`,
`python3`, `go`, `ripgrep`.
Optional: `clangd`/`clang-format` (C/C++), `rust-analyzer`/`rustfmt` via
rustup (Rust), `fd`, a clipboard tool (`wl-clipboard`/`xclip`), `xdg-open`,
and a [Nerd Font](https://www.nerdfonts.com/) for icons.

## Keys

Leader is `<Space>`.

| Keys | |
|---|---|
| `<leader>f` / `<leader>g` / `<leader>bb` | files / live grep / buffers |
| `<leader>r` | resume last picker |
| `<leader>pd` `ps` `pS` `pg` `pk` | diagnostics, symbols (file/workspace), git changes, keymaps |
| `<leader>e`, `-` | file explorer (oil), parent directory |
| `<leader>a` / `<leader>m` / `<leader>1`–`4` | shackle: add file / menu / jump |
| `gd` `grr` `gri` `grn` `gra` `K` | definition, references, implementation, rename, code action, hover |
| `<leader>lf` `ld` `lq` `lh` | format, line diagnostics, diagnostics list, inlay hints |
| `]h` / `[h`, `gh` / `gH` | next/previous git change, stage/reset change |
| `af` `if` `ac` `ic` | function / class text objects |
| `<Tab>` / `<C-y>` | accept completion; `<C-f>`/`<C-b>` scroll docs |
| `<leader>tp` / `<leader>ts` | typst preview / stop |
| `<leader>y` / `<leader>d` | yank / delete to the system clipboard |

`:FormatToggle` (or `:FormatToggle!` for the current buffer) turns format on
save off and on.
