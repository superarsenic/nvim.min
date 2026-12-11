-- 0=================================================0
--                     TREESITTER
-- 0=================================================0
-- nvim-treesitter (main branch) only installs parsers/queries; highlighting
-- and indent are enabled per buffer below. Building parsers needs the
-- tree-sitter CLI (installed via mason, see lsp.lua) and a C compiler.

local parsers = {
	"lua", "luadoc", "vim", "vimdoc", "query",
	"python",
	"c", "cpp",
	"odin",
	"go", "gomod", "gosum", "gowork",
	"rust",
	"bash",
	"javascript", "typescript", "tsx", "jsdoc",
	"svelte", "html", "css",
	"json", "toml", "yaml",
	"typst",
	"markdown", "markdown_inline",
	"regex", "diff", "gitcommit", "git_rebase", "gitignore",
}

require("nvim-treesitter").install(parsers)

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
