-- :checkhealth config
-- Checks everything in lua/config/deps.lua and says how to fix what's missing.

local M = {}

local function install_hint(dep)
	local hints = {}
	if dep.rustup then
		table.insert(hints, "rustup component add " .. dep.rustup)
	end
	if dep.pacman then
		table.insert(hints, "sudo pacman -S " .. dep.pacman)
	end
	if dep.url then
		table.insert(hints, ("curl -fsSL %s | sh, then put ~/.blood/bin on your PATH"):format(dep.url))
	else
		table.insert(hints, "or run ./bootstrap.sh --install in the config directory")
	end
	return hints
end

function M.check()
	local h = vim.health
	local deps = require("config.deps")

	h.start("Neovim")
	local v = vim.version()
	local version = ("%d.%d.%d"):format(v.major, v.minor, v.patch)
	if vim.fn.has("nvim-" .. deps.nvim) == 1 then
		h.ok("Neovim " .. version)
	else
		h.error(("Neovim %s, this config needs >= %s"):format(version, deps.nvim))
	end

	h.start("System tools")
	for _, dep in ipairs(deps.system) do
		local ok, bin = deps.has(dep)
		local label = ("%s — %s"):format(dep.name, dep.why)
		if ok then
			h.ok(label .. (bin ~= dep.name and (" (" .. bin .. ")") or ""))
		elseif bin then
			h.error(label .. (": `%s` is there but doesn't run"):format(bin), install_hint(dep))
		elseif dep.required then
			h.error(label .. ": missing", install_hint(dep))
		else
			h.warn(label .. ": missing (optional)", install_hint(dep))
		end
	end

	h.start("Mason tools")
	local ok_reg, registry = pcall(require, "mason-registry")
	if not ok_reg then
		h.error("mason.nvim is not installed", { "restart Neovim so vim.pack installs it" })
	else
		local missing = vim.tbl_filter(function(name)
			return not registry.is_installed(name)
		end, deps.mason)
		if #missing == 0 then
			h.ok(("all %d tools installed"):format(#deps.mason))
		else
			h.error("not installed: " .. table.concat(missing, ", "), {
				":MasonToolsInstall",
				"check the system tools above: npm, python3 and go are needed to build some of them",
			})
		end
	end

	h.start("Treesitter parsers")
	local ok_ts, ts = pcall(require, "nvim-treesitter")
	if not ok_ts then
		h.error("nvim-treesitter is not installed", { "restart Neovim so vim.pack installs it" })
	else
		local installed = {}
		for _, lang in ipairs(ts.get_installed("parsers")) do
			installed[lang] = true
		end
		local missing = vim.tbl_filter(function(lang)
			return not installed[lang]
		end, deps.parsers)
		if #missing == 0 then
			h.ok(("all %d parsers installed"):format(#deps.parsers))
		else
			local hints = { ":TSInstall " .. table.concat(missing, " ") }
			if vim.fn.executable("tree-sitter") == 0 then
				table.insert(hints, 1, "the tree-sitter CLI is missing: :MasonInstall tree-sitter-cli")
			end
			h.error("not installed: " .. table.concat(missing, ", "), hints)
		end
	end

	h.start("Completion (blink.cmp)")
	local blink = vim.api.nvim_get_runtime_file("lua/blink/cmp/init.lua", false)[1]
	if not blink then
		h.error("blink.cmp is not installed", { "restart Neovim so vim.pack installs it" })
	else
		local root = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(blink))))
		local lib = vim.fn.glob(vim.fs.joinpath(root, "target", "release", "libblink_cmp_fuzzy.*"))
		if lib ~= "" then
			h.ok("Rust fuzzy matcher installed")
		else
			h.warn("Rust fuzzy matcher not downloaded; using the slower Lua matcher", {
				"restart Neovim with an internet connection (blink downloads it on startup)",
			})
		end
	end

	h.start("Fonts")
	if vim.fn.executable("fc-list") == 0 then
		h.info("fc-list not found; can't check for a Nerd Font")
	elseif vim.fn.system({ "fc-list" }):find("Nerd Font") then
		h.ok("a Nerd Font is installed (statusline / completion icons)")
	else
		h.warn("no Nerd Font found: statusline and completion icons will show as boxes", {
			"e.g. sudo pacman -S ttf-jetbrains-mono-nerd, then select it in your terminal",
		})
	end
end

return M
