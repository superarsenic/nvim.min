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
})

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { source = "if_many" },
})

-- built-in LSP completion (accept with <Tab> or <C-y>, navigate with <C-n>/<C-p>)
vim.o.completeopt = "menu,menuone,noselect,popup,fuzzy"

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
