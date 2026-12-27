-- 0=================================================0
--                         LSP
-- 0=================================================0
-- Server configs come from nvim-lspconfig (its lsp/*.lua files); binaries are
-- installed by mason. clangd, rust-analyzer, rustfmt and blood come from the
-- system / rustup / their own installer instead.

require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = require("config.deps").mason, -- list lives in lua/config/deps.lua
	run_on_start = not vim.g.bootstrapping, -- bootstrap.sh installs them itself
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

-- C/C++: clangd uses the project's compile_commands.json / compile_flags.txt /
-- .clangd when there is one. Without, C++ is checked as C++23 (clang's own
-- default is C++17). That flag is invalid for C, so C++ files get their own
-- clangd client with it and C files keep the plain one.
vim.lsp.config("clangd", { filetypes = { "c", "c.doxygen", "objc" } })
local clangd_cpp = vim.deepcopy(vim.lsp.config.clangd)
clangd_cpp.filetypes = { "cpp", "cpp.doxygen", "objcpp", "cuda" }
clangd_cpp.init_options = vim.tbl_extend("force", clangd_cpp.init_options or {}, {
	fallbackFlags = { "-std=c++23" },
})
vim.lsp.config("clangd_cpp", clangd_cpp)

-- Blood: the server is part of the compiler (`blood lsp`). A workspace member
-- belongs to its workspace, so look for that first.
vim.lsp.config("blood", {
	cmd = { "blood", "lsp" },
	filetypes = { "blood" },
	root_markers = { "workspace.blood", "package.blood", ".git" },
	workspace_required = true, -- it only works inside a package
})

vim.lsp.enable({
	"lua_ls",
	"basedpyright",
	"ruff",
	"clangd",
	"clangd_cpp",
	"ols",
	"gopls",
	"rust_analyzer",
	"bashls",
	"vtsls",
	"svelte",
	"jsonls",
	"taplo",
	"tinymist",
	"blood",
})

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { source = "if_many" },
})

-- completion is handled by blink.cmp (lua/completion.lua)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLsp", { clear = true }),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		local buf = args.buf

		-- let basedpyright handle hover for Python
		if client.name == "ruff" then
			client.server_capabilities.hoverProvider = false
		end

		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
		end
		-- Neovim already provides: K hover, grn rename, gra code action,
		-- grr references, gri implementation, grt type def, gO symbols,
		-- [d / ]d diagnostics, <C-s> (insert) signature help
		map("gd", vim.lsp.buf.definition, "Go to definition")
		map("gD", vim.lsp.buf.declaration, "Go to declaration")
	end,
})
