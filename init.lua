-- BASIC
require("keymap")
require("statusline")
require("autocmd")

vim.opt.termguicolors = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.wrap = false
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.opt.expandtab = true -- use spaces instead of tabs
vim.opt.smartindent = true -- smart auto-indent
vim.opt.autoindent = true -- copy indent from current line
vim.o.swapfile = false
vim.o.undofile = true -- keep undo history after closing files
vim.o.scrolloff = 8 -- keep context above/below the cursor
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.inccommand = "split" -- live preview of :s substitutions
vim.o.updatetime = 250 -- faster CursorHold (default 4000ms)

-- folds come from treesitter (see lua/treesitter.lua); start with all open
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldtext = "" -- show the folded line with its normal highlighting
vim.o.winborder = "rounded" -- floats: pickers, hover, diagnostics, oil, mason
vim.o.pumborder = "rounded" -- completion menu
vim.o.laststatus = 3
vim.o.cmdheight = 0

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.showmatch = true
vim.opt.showmode = false

vim.opt.redrawtime = 10000 -- increase neovim redraw tolerance
vim.opt.maxmempattern = 20000 -- increase max memory

-- rebuild treesitter parsers whenever nvim-treesitter is updated
-- (must be defined before vim.pack.add)
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- colorschemes
	{ src = "https://github.com/nyoom-engineering/oxocarbon.nvim" },
	{ src = "https://github.com/vague-theme/vague.nvim.git" },
	{ src = "https://github.com/alljokecake/naysayer-theme.nvim" },

	-- other
	{ src = "https://github.com/stevearc/oil.nvim" },
	{ src = "https://github.com/echasnovski/mini.pick" },
	{ src = "https://github.com/echasnovski/mini.pairs" },
	{ src = "https://github.com/echasnovski/mini.extra" },
	{ src = "https://github.com/echasnovski/mini.diff" },
	{ src = "https://github.com/echasnovski/mini.ai" },
	{ src = "https://github.com/echasnovski/mini.icons" },
	{ src = "https://github.com/superarsenic/shackle.nvim" },
	{ src = "https://github.com/folke/which-key.nvim" },

	-- treesitter / lsp / formatting
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	-- only its queries are used (by mini.ai for function/class text objects)
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
	{ src = "https://github.com/stevearc/conform.nvim" },
	-- completion; 1.* pins to releases so the prebuilt fuzzy matcher is downloaded
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
})

require("mini.pick").setup()
require("mini.pairs").setup()
require("mini.extra").setup() -- extra pickers: diagnostics, lsp, git_hunks, keymaps...

-- git change signs in the sign column; ]h/[h jump, gh/gH apply/reset, ih textobject
require("mini.diff").setup({ view = { style = "sign" } })

-- text objects: af/if function, ac/ic class (treesitter), plus mini.ai's
-- defaults (a = argument, q = quote, b = bracket, ...)
local ai = require("mini.ai")
ai.setup({
	n_lines = 500,
	custom_textobjects = {
		f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
		c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
	},
})

-- file icons (Nerd Font) for oil, and which-key picks them up too
require("mini.icons").setup()

require("oil").setup()

require("which-key").setup({
	-- narrow and tall rather than wide: at most 80 columns (still room for
	-- the 3 <leader> columns), up to 60% of the screen height; anchored to
	-- the bottom-right corner (col = -1)
	win = { border = vim.o.winborder, width = { max = 80 }, height = { min = 4, max = 0.6 }, col = -1 },
	sort = { "manual", "mod" }, -- keep the order of lua/leader.lua
	-- columns are at least 28% wide: the <leader> popup (short labels) gets
	-- exactly 3 columns, one set of keys each (see lua/leader.lua); popups
	-- with longer labels (e.g. after `y`) get wider columns instead of
	-- cutting the text off
	layout = { width = { min = 0.28 } },
	-- which-key's Space icon has a trailing space, which made the "󱁐" in the
	-- <leader> popup's title sit off-center
	icons = { keys = { Space = "󱁐" } },
})

require("lsp") -- first: sets up mason (its bin dir goes on PATH)
require("treesitter")
require("completion")
require("format")
require("typst_preview")
require("update")
require("leader") -- all <leader> keys, after the plugins they use

vim.cmd("colorscheme vague")
