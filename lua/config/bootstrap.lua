-- Neovim side of ./bootstrap.sh: installs, in order and waiting for each,
-- plugins -> mason tools -> treesitter parsers -> blink's fuzzy matcher,
-- then reports what failed. Run through bootstrap.sh, which sets
-- g:bootstrapping so lua/treesitter.lua doesn't start its own parser install.

local M = {}

local function out(msg)
	io.stdout:write(msg .. "\n")
	io.stdout:flush()
end

function M.run()
	local deps = require("config.deps")
	local failed = {}

	-- 1. plugins: vim.pack.add installed them while init.lua was loading
	local plugins = vim.pack.get()
	local missing_plugins = {}
	for _, p in ipairs(plugins) do
		if not vim.uv.fs_stat(p.path) then
			table.insert(missing_plugins, p.spec.name)
		end
	end
	if #missing_plugins > 0 then
		table.insert(failed, "plugins: " .. table.concat(missing_plugins, ", "))
	end
	out(("[1/4] plugins: %d/%d installed"):format(#plugins - #missing_plugins, #plugins))

	-- 2. mason tools
	out("[2/4] mason: installing tools (can take a few minutes)...")
	vim.cmd("MasonToolsInstallSync")
	local registry = require("mason-registry")
	local missing_tools = vim.tbl_filter(function(name)
		return not registry.is_installed(name)
	end, deps.mason)
	if #missing_tools > 0 then
		table.insert(failed, "mason: " .. table.concat(missing_tools, ", "))
	end
	out(("      %d/%d tools installed"):format(#deps.mason - #missing_tools, #deps.mason))

	-- 3. treesitter parsers (needs the tree-sitter CLI from step 2)
	out("[3/4] treesitter: building parsers...")
	if vim.fn.executable("tree-sitter") == 0 then
		table.insert(failed, "treesitter: tree-sitter CLI missing, parsers not built")
	else
		local ts = require("nvim-treesitter")
		ts.install(deps.parsers):wait(30 * 60 * 1000)
		local installed = {}
		for _, lang in ipairs(ts.get_installed("parsers")) do
			installed[lang] = true
		end
		local missing_parsers = vim.tbl_filter(function(lang)
			return not installed[lang]
		end, deps.parsers)
		if #missing_parsers > 0 then
			table.insert(failed, "treesitter: " .. table.concat(missing_parsers, ", "))
		end
		out(("      %d/%d parsers installed"):format(#deps.parsers - #missing_parsers, #deps.parsers))
	end

	-- 4. blink.cmp downloads its Rust matcher in the background on startup
	out("[4/4] blink.cmp: waiting for the fuzzy matcher download...")
	local blink = vim.api.nvim_get_runtime_file("lua/blink/cmp/init.lua", false)[1]
	local root = blink and vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(blink))))
	local function have_lib()
		return root and vim.fn.glob(vim.fs.joinpath(root, "target", "release", "libblink_cmp_fuzzy.*")) ~= ""
	end
	vim.wait(60000, have_lib, 200)
	if not have_lib() then
		table.insert(failed, "blink.cmp: fuzzy matcher not downloaded (falls back to the Lua matcher)")
	end

	out("")
	if #failed == 0 then
		out("Done. Everything installed; :checkhealth config shows the details.")
		vim.cmd("qall!")
	else
		out("Finished with problems:")
		for _, f in ipairs(failed) do
			out("  - " .. f)
		end
		out("Run :checkhealth config inside Neovim for hints.")
		vim.cmd("cquit 1")
	end
end

return M
