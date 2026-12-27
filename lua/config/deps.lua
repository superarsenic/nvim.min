-- 0=================================================0
--                    DEPENDENCIES
-- 0=================================================0
-- Single list of everything this config needs, used by:
--   lua/lsp.lua           mason tools to install
--   lua/treesitter.lua    parsers to install
--   lua/config/health.lua :checkhealth config
--   bootstrap.sh          (runs this file as a script to find missing tools)

local M = {}

-- Neovim version the config is written for
M.nvim = "0.13"

-- System tools. `bins` are alternatives (any one is enough); `pacman` is the
-- Arch/CachyOS package; `url` is an install script, for tools without one;
-- `required = false` means only some features need it.
M.system = {
	{ name = "git", bins = { "git" }, pacman = "git", required = true, why = "plugins (vim.pack), git signs/branch" },
	{ name = "curl", bins = { "curl" }, pacman = "curl", required = true, why = "mason downloads" },
	{ name = "unzip", bins = { "unzip" }, pacman = "unzip", required = true, why = "mason downloads" },
	{ name = "tar", bins = { "tar" }, pacman = "tar", required = true, why = "mason downloads" },
	{ name = "gzip", bins = { "gzip" }, pacman = "gzip", required = true, why = "mason downloads" },
	{ name = "C compiler", bins = { "cc", "gcc", "clang" }, pacman = "gcc", required = true, why = "building treesitter parsers" },
	{ name = "node + npm", bins = { "npm" }, pacman = "npm", required = true, why = "mason: bash/ts/svelte/json servers, prettierd" },
	{ name = "python3", bins = { "python3" }, pacman = "python", required = true, why = "mason: basedpyright" },
	{ name = "go", bins = { "go" }, pacman = "go", required = true, why = "mason: gopls, goimports" },
	{ name = "ripgrep", bins = { "rg" }, pacman = "ripgrep", required = true, why = "live grep (<leader>g)" },

	{ name = "clangd", bins = { "clangd" }, pacman = "clang", required = false, why = "C/C++ LSP" },
	{ name = "clang-format", bins = { "clang-format" }, pacman = "clang", required = false, why = "C/C++ formatting" },
	{
		name = "rust-analyzer",
		bins = { "rust-analyzer" },
		check = { "rust-analyzer", "--version" }, -- rustup ships a shim that fails without the component
		pacman = "rust-analyzer",
		rustup = "rust-analyzer",
		required = false,
		why = "Rust LSP",
	},
	{
		name = "rustfmt",
		bins = { "rustfmt" },
		check = { "rustfmt", "--version" },
		pacman = "rust",
		rustup = "rustfmt",
		required = false,
		why = "Rust formatting",
	},
	{
		name = "blood",
		bins = { "blood" },
		url = "https://blood-lang.org/install.sh", -- not packaged: has its own installer
		required = false,
		why = "Blood LSP",
	},
	{ name = "fd", bins = { "fd" }, pacman = "fd", required = false, why = "faster file picker" },
	{ name = "clipboard tool", bins = { "wl-copy", "xclip", "xsel" }, pacman = "wl-clipboard", required = false, why = '"+ register (<leader>y)' },
	{ name = "xdg-open", bins = { "xdg-open" }, pacman = "xdg-utils", required = false, why = "opening the typst preview" },
}

-- Installed by mason (lua/lsp.lua). clangd, rust-analyzer, rustfmt come from
-- the system / rustup instead.
M.mason = {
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
	"tree-sitter-cli", -- builds the treesitter parsers
}

-- Treesitter parsers (lua/treesitter.lua)
M.parsers = {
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
	"blood",
	"markdown", "markdown_inline",
	"regex", "diff", "gitcommit", "git_rebase", "gitignore",
}

--- Whether a system dependency is available.
---@return boolean ok, string? found which binary was found
function M.has(dep)
	for _, bin in ipairs(dep.bins) do
		if vim.fn.executable(bin) == 1 then
			if dep.check then
				local ok, res = pcall(function()
					return vim.system(dep.check, { text = true }):wait(5000)
				end)
				return ok and res.code == 0, bin
			end
			return true, bin
		end
	end
	return false
end

--- Missing system dependencies.
---@return table[] missing
function M.missing()
	return vim.tbl_filter(function(dep)
		return not M.has(dep)
	end, M.system)
end

-- ── script mode ─────────────────────────────────────────────────────────
-- nvim --clean --headless -l lua/config/deps.lua
-- Prints one line per missing tool, "|"-separated (empty fields allowed):
--   required/optional | name | pacman pkg | rustup component | why
-- Exit code 1 when a required tool is missing.
if _G.arg and _G.arg[0] and _G.arg[0]:match("deps%.lua$") then
	local code = 0
	if vim.fn.has("nvim-" .. M.nvim) == 0 then
		io.stdout:write(("required|neovim >= %s|neovim||this config uses %s features\n"):format(M.nvim, M.nvim))
		code = 1
	end
	for _, dep in ipairs(M.missing()) do
		io.stdout:write(table.concat({
			dep.required and "required" or "optional",
			dep.name,
			dep.pacman or "",
			dep.rustup or "",
			dep.why,
		}, "|") .. "\n")
		if dep.required then
			code = 1
		end
	end
	os.exit(code)
end

return M
