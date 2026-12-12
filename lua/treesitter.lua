-- 0=================================================0
--                     TREESITTER
-- 0=================================================0
-- nvim-treesitter (main branch) only installs parsers/queries; highlighting
-- and indent are enabled per buffer below. Building parsers needs the
-- tree-sitter CLI (installed via mason) and a C compiler.

local parsers = require("config.deps").parsers -- list lives in lua/config/deps.lua

-- On a fresh machine the tree-sitter CLI isn't there yet: mason installs it
-- (lua/lsp.lua, loaded before this file so mason's bin dir is on PATH), so
-- install the parsers as soon as that finishes instead of failing now.
if vim.g.bootstrapping then
	-- bootstrap.sh installs them itself, in order (lua/config/bootstrap.lua)
elseif vim.fn.executable("tree-sitter") == 1 then
	require("nvim-treesitter").install(parsers)
else
	require("mason-registry"):on(
		"package:install:success",
		vim.schedule_wrap(function(pkg)
			if pkg.name == "tree-sitter-cli" then
				require("nvim-treesitter").install(parsers)
			end
		end)
	)
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
	callback = function(args)
		-- no-op (returns false) when there's no parser for this filetype
		if not pcall(vim.treesitter.start, args.buf) then
			return
		end
		vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		vim.wo[0][0].foldmethod = "expr"
		vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
	end,
})
