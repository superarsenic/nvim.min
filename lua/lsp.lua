-- 0=================================================0
--                         LSP
-- 0=================================================0
-- Server configs come from nvim-lspconfig (its lsp/*.lua files); binaries are
-- installed by mason. clangd, rust-analyzer and rustfmt come from the
-- system / rustup instead.

require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		-- language servers
		"lua-language-server",
		"basedpyright",
		"ruff",
		"ols",
		"gopls",
		"bash-language-server",
		"vtsls",
		"svelte-language-server",
		"json-lsp",
		"taplo",
		"tinymist",
		-- formatters / linters
		"stylua",
		"goimports",
		"shfmt",
		"shellcheck", -- used by bash-language-server for diagnostics
		"prettierd",
		-- tools
		"tree-sitter-cli",
	},
})

-- Lua: teach lua_ls about the Neovim runtime when editing this config (or
-- any project without its own .luarc.json)
vim.lsp.config("lua_ls", {
	on_init = function(client)
		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if
				path ~= vim.fn.stdpath("config")
				and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
			then
				return
			end
		end
		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
			workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
		})
	end,
	settings = { Lua = {} },
})

-- Typst: format with typstyle (bundled in tinymist, used via LSP formatting)
vim.lsp.config("tinymist", {
	settings = { formatterMode = "typstyle" },
})

vim.lsp.enable({
	"lua_ls",
	"basedpyright",
	"ruff",
	"clangd",
	"ols",
	"gopls",
	"rust_analyzer",
	"bashls",
	"vtsls",
	"svelte",
	"jsonls",
	"taplo",
	"tinymist",
})

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { source = "if_many" },
})

-- built-in LSP completion (accept with <Tab> or <C-y>, navigate with <C-n>/<C-p>)
vim.o.completeopt = "menu,menuone,noselect,popup,fuzzy"

vim.o.pumheight = 8 -- at most 8 items tall

-- The documentation window ("popup" in 'completeopt') opens beside the menu,
-- which doesn't fit in a narrow (half-screen) editor. Move it under the menu
-- (or above it when the menu opens above the cursor), as wide as the menu,
-- with the same border. Neovim re-places the window when the selection
-- changes and LSP docs arrive asynchronously, so while the menu is open a
-- short timer keeps it where we want it.
local DOCS_MAX_HEIGHT = 12

local function place_completion_docs()
	if vim.fn.pumvisible() == 0 then
		return
	end
	-- preview_winid is only returned when "selected" is requested
	local win = vim.fn.complete_info({ "selected" }).preview_winid
	if not (win and vim.api.nvim_win_is_valid(win)) then
		return
	end
	local cfg = vim.api.nvim_win_get_config(win)
	if cfg.hide then
		return
	end
	local pum = vim.fn.pum_getpos()
	if not pum.row then
		return
	end

	-- pum_getpos() (0.13): row is the top border row, col the first text
	-- column, height/width the items area; add border and scrollbar
	local pb = (vim.o.pumborder ~= "" and vim.o.pumborder ~= "none") and 1 or 0
	local pum_top = pum.row
	local pum_bottom = pum.row + pum.height + 2 * pb - 1
	local pum_left = pum.col - pb
	local outer_width = pum.width + (pum.scrollbar and 1 or 0) + 2 * pb

	-- decide where it goes before touching the window
	local cursor_row = vim.fn.screenpos(0, vim.fn.line("."), vim.fn.col(".")).row - 1
	local screen_bottom = vim.o.lines - vim.o.cmdheight - (vim.o.laststatus > 0 and 1 or 0) - 1
	local db = pb -- docs use the same border style as the menu
	local below = pum_top > cursor_row
	local avail = below and (screen_bottom - pum_bottom - 2 * db) or (pum_top - 2 * db)
	if avail < 1 then
		return -- no room; leave Neovim's placement
	end

	local width = math.min(math.max(outer_width - 2 * db, 20), vim.o.columns - 2 * db)
	local col = math.max(math.min(pum_left, vim.o.columns - width - 2 * db), 0)

	-- wrap at word boundaries, at the new width, then size the height to it
	vim.wo[win].linebreak = true
	if cfg.width ~= width then
		vim.api.nvim_win_set_config(win, { width = width })
	end
	local text_height = vim.api.nvim_win_text_height(win, {}).all
	local height = math.max(1, math.min(text_height, avail, DOCS_MAX_HEIGHT))
	local row = below and (pum_bottom + 1) or (pum_top - height - 2 * db)

	local want = { relative = "editor", row = row, col = col, width = width, height = height }
	local border = cfg.border
	local has_border = not (border == nil or border == "none" or (type(border) == "table" and border[1] == ""))
	if not has_border then
		want.border = vim.o.pumborder
	end
	if has_border and cfg.row == row and cfg.col == col and cfg.width == width and cfg.height == height then
		return -- already in place
	end
	vim.api.nvim_win_set_config(win, want)
end

local docs_timer = assert(vim.uv.new_timer())
local docs_group = vim.api.nvim_create_augroup("UserCompletionDocs", { clear = true })

vim.api.nvim_create_autocmd("CompleteChanged", {
	group = docs_group,
	callback = function()
		vim.schedule(place_completion_docs)
		if not docs_timer:is_active() then
			docs_timer:start(20, 20, vim.schedule_wrap(function()
				if vim.fn.pumvisible() == 0 then
					docs_timer:stop()
					return
				end
				place_completion_docs()
			end))
		end
	end,
})

vim.api.nvim_create_autocmd({ "CompleteDone", "InsertLeave" }, {
	group = docs_group,
	callback = function()
		docs_timer:stop()
	end,
})

-- <Tab>: accept completion (the first item if none is selected), otherwise
-- jump to the next snippet placeholder, otherwise insert a tab
vim.keymap.set({ "i", "s" }, "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
	elseif vim.snippet.active({ direction = 1 }) then
		return "<Cmd>lua vim.snippet.jump(1)<CR>"
	end
	return "<Tab>"
end, { expr = true, desc = "Accept completion / next snippet field" })

vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
	if vim.snippet.active({ direction = -1 }) then
		return "<Cmd>lua vim.snippet.jump(-1)<CR>"
	end
	return "<S-Tab>"
end, { expr = true, desc = "Previous snippet field" })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLsp", { clear = true }),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		local buf = args.buf

		-- let basedpyright handle hover for Python
		if client.name == "ruff" then
			client.server_capabilities.hoverProvider = false
		end

		if client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
		end

		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
		end
		-- Neovim already provides: K hover, grn rename, gra code action,
		-- grr references, gri implementation, grt type def, gO symbols,
		-- [d / ]d diagnostics, <C-s> (insert) signature help
		map("gd", vim.lsp.buf.definition, "Go to definition")
		map("gD", vim.lsp.buf.declaration, "Go to declaration")
		map("<leader>ld", vim.diagnostic.open_float, "Line diagnostics")
		map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics to loclist")
		map("<leader>lh", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
		end, "Toggle inlay hints")
	end,
})
