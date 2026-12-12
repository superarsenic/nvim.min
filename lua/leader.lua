-- 0=================================================0
--                    LEADER KEYS
-- 0=================================================0
-- Every <leader> mapping lives here, defined through which-key in the order
-- the popup shows them (sort = "manual" in init.lua). The popup fills
-- columns top to bottom, always 3 of them (layout in init.lua), so with 6
-- entries per set each column is one set:
--   navigation (f g e + Search/LSP/Buffers) | shackle | editing
-- and each set shares an icon color. Other keymaps are in lua/keymap.lua;
-- the typst preview keys (<leader>lp / <leader>lP, in the LSP group) are
-- buffer-local, in lua/typst_preview.lua.

local wk = require("which-key")
local shackle = require("shackle")

local function pick(what)
	return "<cmd>Pick " .. what .. "<CR>"
end

local function icon(glyph, color)
	return { icon = glyph, color = color }
end

local specs = {
	-- ── find ────────────────────────────────────────────────────────────
	{ "<leader>f", pick("files"), desc = "Find files", icon = icon("\u{f15b}", "azure") }, -- nf-fa-file
	{ "<leader>g", pick("grep_live"), desc = "Grep", icon = icon("\u{f002}", "azure") }, -- nf-fa-search
	{ "<leader>e", "<cmd>Oil<CR>", desc = "Explorer", icon = icon("\u{f07b}", "azure") }, -- nf-fa-folder

	-- ── groups (search, LSP, buffers) ───────────────────────────────────
	{ "<leader>s", group = "Search", icon = icon("\u{f002}", "cyan") },
	{ "<leader>sb", pick("buffers"), desc = "Buffers" },
	{ "<leader>sh", pick("help"), desc = "Help" },
	{ "<leader>sk", pick("keymaps"), desc = "Keymaps" },
	{ "<leader>sd", pick("diagnostic"), desc = "Diagnostics" },
	{ "<leader>sc", pick("git_hunks"), desc = "Git changes" },
	{ "<leader>sr", pick("resume"), desc = "Resume" },

	{ "<leader>l", group = "LSP / code", mode = { "n", "x" }, icon = icon("\u{f121}", "purple") }, -- nf-fa-code
	{
		"<leader>lf",
		function()
			require("conform").format({ async = true })
		end,
		mode = { "n", "x" },
		desc = "Format",
	},
	{ "<leader>ls", pick("lsp scope='document_symbol'"), desc = "Symbols" },
	{ "<leader>lS", pick("lsp scope='workspace_symbol'"), desc = "All symbols" },
	{ "<leader>ld", vim.diagnostic.open_float, desc = "Line diags" },
	{ "<leader>lq", vim.diagnostic.setloclist, desc = "Diags list" },
	{
		"<leader>lh",
		function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
		end,
		desc = "Inlay hints",
	},

	{ "<leader>b", group = "Buffers", icon = icon("\u{f24d}", "yellow") }, -- nf-fa-clone
	{ "<leader>bn", "<cmd>bnext<CR>", desc = "Next buffer" },
	{ "<leader>bp", "<cmd>bprevious<CR>", desc = "Prev buffer" },
	{
		"<leader>by",
		function()
			local path = vim.fn.expand("%:p")
			vim.fn.setreg("+", path)
			vim.notify("copied: " .. path)
		end,
		desc = "Copy path",
	},

	-- ── shackle ─────────────────────────────────────────────────────────
	{ "<leader>a", shackle.add, desc = "Shackle add", icon = icon("\u{f0c1}", "orange") }, -- nf-fa-link
	{ "<leader>m", shackle.toggle_menu, desc = "Shackle menu", icon = icon("\u{f0c1}", "orange") },
}
for i = 1, 4 do
	table.insert(specs, {
		"<leader>" .. i,
		function()
			shackle.select(i)
		end,
		desc = "Shackle " .. i,
		icon = icon("\u{f0c1}", "orange"),
	})
end

vim.list_extend(specs, {
	-- ── editing ─────────────────────────────────────────────────────────
	{ "<leader>w", "<cmd>write<CR>", desc = "Write", icon = icon("\u{f0c7}", "green") }, -- nf-fa-save
	{ "<leader>q", "<cmd>quit<CR>", desc = "Quit", icon = icon("\u{f011}", "green") }, -- nf-fa-power_off
	{ "<leader>o", "<cmd>update<CR><cmd>source<CR>", desc = "Source file", icon = icon("\u{f021}", "green") }, -- nf-fa-refresh
	{ "<leader>c", "<cmd>nohlsearch<CR>", desc = "Clear search", icon = icon("\u{f12d}", "green") }, -- nf-fa-eraser
	{ "<leader>y", '"+y', mode = { "n", "x" }, desc = "Copy", icon = icon("\u{f0c5}", "green") }, -- nf-fa-copy
	{ "<leader>d", '"+d', mode = { "n", "x" }, desc = "Cut", icon = icon("\u{f0c4}", "green") }, -- nf-fa-cut

	-- ── visual mode: wrap the selection ─────────────────────────────────
	{ '<leader>"', '<Esc>`>a"<Esc>`<i"', mode = "x", desc = 'Wrap in " "', icon = icon("\u{f10d}", "grey") }, -- nf-fa-quote_left
	{ "<leader>'", "<Esc>`>a'<Esc>`<i'", mode = "x", desc = "Wrap in ' '", icon = icon("\u{f10d}", "grey") },
	{ "<leader>(", "<Esc>`>a)<Esc>`<i(", mode = "x", desc = "Wrap in ( )", icon = icon("\u{f10d}", "grey") },
	{ "<leader>{", "<Esc>`>a}<Esc>`<i{", mode = "x", desc = "Wrap in { }", icon = icon("\u{f10d}", "grey") },
	{ "<leader><", "<Esc>`>a><Esc>`<i<", mode = "x", desc = "Wrap in < >", icon = icon("\u{f10d}", "grey") },
})

wk.add(specs)
