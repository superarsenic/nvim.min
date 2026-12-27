# nvim.min

A small Neovim config built on Neovim's own plugin manager (`vim.pack`).

- **Languages:** Lua, Python, C/C++, Odin, Go, Rust, Bash, JS/TS (React/Solid),
  Svelte, JSON, TOML, Typst — LSP, treesitter highlighting/indent/folds and
  format on save. [Blood](https://blood-lang.org) too, except formatting, which
  its language server doesn't offer yet.
- **Plugins:** mini.pick (+ mini.extra), mini.pairs, mini.diff, mini.ai, mini.icons, oil,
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
rustup (Rust), [`blood`](https://blood-lang.org) (Blood), `fd`, a clipboard tool (`wl-clipboard`/`xclip`), `xdg-open`,
and a [Nerd Font](https://www.nerdfonts.com/) for icons.

## Keys

Leader is `<Space>`; which-key shows the `<leader>` keys in three columns:
navigation, shackle, editing. All of them are defined in `lua/leader.lua`.

| Keys | |
|---|---|
| `<leader>f` / `g` / `e` | find files / grep / explorer (oil); `-` opens the parent directory |
| `<leader>s` + `b` `h` `k` `d` `c` `r` | search: buffers, help, keymaps, diagnostics, git changes, resume |
| `<leader>l` + `f` `s` `S` `d` `q` `h` | LSP: format, symbols, all symbols, line diagnostics, diagnostics list, inlay hints |
| `<leader>lp` / `lP` | typst preview / stop (in typst files) |
| `<leader>b` + `n` `p` `y` | buffers: next, previous, copy file path |
| `<leader>a` / `m` / `1`–`4` | shackle: add file / menu / jump |
| `<leader>w` `q` `o` `c` | write, quit, source file, clear search highlight |
| `<leader>y` / `d` | copy / cut to the system clipboard |
| `<leader>"` `'` `(` `{` `<` (visual) | wrap the selection |
| `gd` `grr` `gri` `grn` `gra` `K` | definition, references, implementation, rename, code action, hover |
| `]h` / `[h`, `gh` / `gH` | next/previous git change, stage/reset change |
| `af` `if` `ac` `ic` | function / class text objects |
| `<Tab>` / `<C-y>` | accept completion; `<C-f>`/`<C-b>` scroll docs |

`:FormatToggle` (or `:FormatToggle!` for the current buffer) turns format on
save off and on.
