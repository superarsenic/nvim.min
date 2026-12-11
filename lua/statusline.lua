-- 0=================================================0
--                     STATUSLINE
-- 0=================================================0
-- One global statusline (laststatus=3), rendered by Statusline.render().
--
--  NORMAL  init.lua [+]   master +3 ~1 -2  │  E2 W1   lua_ls  lua  1.2K  42:7  31%
--
-- Colors are derived from the active colorscheme, so it follows whichever
-- theme is loaded.

local M = {}
local group = vim.api.nvim_create_augroup("UserStatusline", { clear = true })

local function redraw()
	vim.cmd.redrawstatus()
end

-- escape text so it can't be interpreted as statusline items
local function esc(s)
	return (s:gsub("%%", "%%%%"))
end

local function hl(name, text)
	return "%#" .. name .. "#" .. text .. "%*"
end

-- ── highlights ──────────────────────────────────────────────────────────

local mode_colors = {
	normal = "Function",
	insert = "String",
	visual = "Statement",
	replace = "DiagnosticError",
	command = "DiagnosticWarn",
	terminal = "Constant",
}

local function get(name, attr)
	return vim.api.nvim_get_hl(0, { name = name, link = false })[attr]
end

local function set_highlights()
	local bg = get("StatusLine", "bg") or get("Normal", "bg")
	local dark = get("Normal", "bg") or bg
	for mode, src in pairs(mode_colors) do
		local color = get(src, "fg")
		vim.api.nvim_set_hl(0, "StlMode_" .. mode, { fg = dark, bg = color, bold = true })
		vim.api.nvim_set_hl(0, "StlModeSep_" .. mode, { fg = color, bg = bg })
	end
	local function fg_of(name, src)
		vim.api.nvim_set_hl(0, name, { fg = get(src, "fg"), bg = bg })
	end
	fg_of("StlError", "DiagnosticError")
	fg_of("StlWarn", "DiagnosticWarn")
	fg_of("StlInfo", "DiagnosticInfo")
	fg_of("StlHint", "DiagnosticHint")
	fg_of("StlAdded", "Added")
	fg_of("StlChanged", "Changed")
	fg_of("StlRemoved", "Removed")
	fg_of("StlMuted", "Comment")
	fg_of("StlModified", "DiagnosticWarn")
	vim.api.nvim_set_hl(0, "StlRecording", { fg = get("DiagnosticError", "fg"), bg = bg, bold = true })
	vim.api.nvim_set_hl(0, "StlBold", { fg = get("StatusLine", "fg"), bg = bg, bold = true })
end

set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlights })

-- ── mode ────────────────────────────────────────────────────────────────

local modes = {
	n = { "NORMAL", "normal" },
	no = { "O-PENDING", "normal" },
	i = { "INSERT", "insert" },
	ic = { "INSERT", "insert" },
	v = { "VISUAL", "visual" },
	V = { "V-LINE", "visual" },
	["\22"] = { "V-BLOCK", "visual" },
	s = { "SELECT", "visual" },
	S = { "S-LINE", "visual" },
	["\19"] = { "S-BLOCK", "visual" },
	R = { "REPLACE", "replace" },
	Rv = { "V-REPLACE", "replace" },
	c = { "COMMAND", "command" },
	r = { "PROMPT", "command" },
	["!"] = { "SHELL", "terminal" },
	t = { "TERMINAL", "terminal" },
	nt = { "NORMAL", "normal" },
}

local function mode()
	local m = vim.api.nvim_get_mode().mode
	local info = modes[m] or modes[m:sub(1, 1)] or { m, "normal" }
	return hl("StlMode_" .. info[2], " " .. info[1] .. " ") .. hl("StlModeSep_" .. info[2], "\u{e0b4}")
end

-- ── git (branch + diff stats, fetched async per buffer) ─────────────────

local function update_git(buf)
	if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
		return
	end
	local name = vim.api.nvim_buf_get_name(buf)
	local dir = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
	if not dir or not vim.uv.fs_stat(dir) then
		return
	end

	local function set(key, value)
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(buf) then
				vim.b[buf][key] = value
				redraw()
			end
		end)
	end

	vim.system({ "git", "branch", "--show-current" }, { cwd = dir, text = true }, function(res)
		set("stl_branch", res.code == 0 and vim.trim(res.stdout or "") or "")
	end)

	if name == "" or not vim.uv.fs_stat(name) then
		set("stl_diff", nil)
		return
	end
	-- added/changed/removed line counts vs. the index, from the unified diff
	vim.system({ "git", "diff", "-U0", "--no-color", "--no-ext-diff", "--", name }, { cwd = dir, text = true }, function(res)
		if res.code ~= 0 then
			return set("stl_diff", nil)
		end
		local added, changed, removed = 0, 0, 0
		for old, new in (res.stdout or ""):gmatch("\n@@ %-%d+,?(%d*) %+%d+,?(%d*) @@") do
			old, new = tonumber(old) or 1, tonumber(new) or 1
			local common = math.min(old, new)
			changed = changed + common
			added = added + new - common
			removed = removed + old - common
		end
		set("stl_diff", { added, changed, removed })
	end)
end

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "BufWritePost" }, {
	group = group,
	callback = function(args)
		update_git(args.buf)
	end,
})

local function git()
	local branch = vim.b.stl_branch
	if not branch or branch == "" then
		return ""
	end
	local out = { "\u{e725} " .. esc(branch) }
	local d = vim.b.stl_diff
	if d then
		if d[1] > 0 then
			table.insert(out, hl("StlAdded", "+" .. d[1]))
		end
		if d[2] > 0 then
			table.insert(out, hl("StlChanged", "~" .. d[2]))
		end
		if d[3] > 0 then
			table.insert(out, hl("StlRemoved", "-" .. d[3]))
		end
	end
	return table.concat(out, " ")
end

-- ── file ────────────────────────────────────────────────────────────────

local function file()
	local name = vim.api.nvim_buf_get_name(0)
	local out = (name == "" and "[No Name]" or "%f")
	if vim.bo.modified then
		out = out .. hl("StlModified", " \u{f111}") -- nf-fa-circle
	end
	if vim.bo.readonly or not vim.bo.modifiable then
		out = out .. hl("StlMuted", " \u{f023}") -- nf-fa-lock
	end
	return out
end

local icons = {
	lua = "\u{e620}", -- nf-dev-lua
	python = "\u{e73c}", -- nf-dev-python
	javascript = "\u{e74e}", -- nf-dev-javascript
	typescript = "\u{e628}", -- nf-dev-typescript
	javascriptreact = "\u{e7ba}",
	typescriptreact = "\u{e7ba}",
	html = "\u{e736}", -- nf-dev-html5
	css = "\u{e749}", -- nf-dev-css3
	scss = "\u{e749}",
	json = "\u{e60b}", -- nf-dev-json
	markdown = "\u{e73e}", -- nf-dev-markdown
	vim = "\u{e62b}", -- nf-dev-vim
	sh = "\u{f489}", -- nf-oct-terminal
	bash = "\u{f489}",
	zsh = "\u{f489}",
	rust = "\u{e7a8}", -- nf-dev-rust
	go = "\u{e724}", -- nf-dev-go
	c = "\u{e61e}", -- nf-dev-c
	cpp = "\u{e61d}", -- nf-dev-cplusplus
	odin = "\u{f0e7}", -- nf-fa-bolt
	java = "\u{e738}", -- nf-dev-java
	php = "\u{e73d}", -- nf-dev-php
	ruby = "\u{e739}", -- nf-dev-ruby
	swift = "\u{e755}", -- nf-dev-swift
	kotlin = "\u{e634}",
	dart = "\u{e798}",
	elixir = "\u{e62d}",
	haskell = "\u{e777}",
	sql = "\u{e706}",
	yaml = "\u{f481}",
	toml = "\u{e615}",
	xml = "\u{f05c}",
	dockerfile = "\u{f308}", -- nf-linux-docker
	gitcommit = "\u{f418}", -- nf-oct-git_commit
	gitconfig = "\u{f1d3}", -- nf-fa-git
	vue = "\u{f0844}", -- nf-md-vuejs
	svelte = "\u{e697}",
	astro = "\u{e6b3}", -- nf-seti-astro
}

local function filetype()
	local ft = vim.bo.filetype
	if ft == "" then
		return ""
	end
	return (icons[ft] or "\u{f15b}") .. " " .. ft
end

local function file_size()
	local size = vim.fn.getfsize(vim.fn.expand("%"))
	if size <= 0 then
		return ""
	elseif size < 1024 then
		return size .. "B"
	elseif size < 1024 * 1024 then
		return string.format("%.1fK", size / 1024)
	end
	return string.format("%.1fM", size / 1024 / 1024)
end

-- only shown when unusual
local function encoding()
	local out = {}
	local enc = vim.bo.fileencoding
	if enc ~= "" and enc ~= "utf-8" then
		table.insert(out, enc)
	end
	if vim.bo.fileformat ~= "unix" then
		table.insert(out, vim.bo.fileformat)
	end
	return table.concat(out, " ")
end

-- ── lsp / diagnostics ───────────────────────────────────────────────────

local function diagnostics()
	local counts = vim.diagnostic.count(0)
	local S = vim.diagnostic.severity
	local out = {}
	for _, d in ipairs({
		{ S.ERROR, "StlError", "\u{f057}" }, -- nf-fa-times_circle
		{ S.WARN, "StlWarn", "\u{f071}" }, -- nf-fa-warning
		{ S.INFO, "StlInfo", "\u{f05a}" }, -- nf-fa-info_circle
		{ S.HINT, "StlHint", "\u{f0eb}" }, -- nf-fa-lightbulb_o
	}) do
		local n = counts[d[1]]
		if n and n > 0 then
			table.insert(out, hl(d[2], d[3] .. " " .. n))
		end
	end
	return table.concat(out, " ")
end

local function lsp()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if #clients == 0 then
		return ""
	end
	local progress = vim.lsp.status()
	if progress ~= "" then
		-- e.g. "lua_ls: 40% Loading workspace" — keep it short
		progress = progress:gsub("%s+", " ")
		if #progress > 40 then
			progress = progress:sub(1, 39) .. "…"
		end
		return hl("StlMuted", "\u{f110} " .. esc(progress)) -- nf-fa-spinner
	end
	local names = vim.tbl_map(function(c)
		return c.name
	end, clients)
	return hl("StlMuted", "\u{f085} " .. esc(table.concat(names, ","))) -- nf-fa-cogs
end

vim.api.nvim_create_autocmd({ "DiagnosticChanged", "LspAttach", "LspDetach", "LspProgress" }, {
	group = group,
	callback = function()
		vim.schedule(redraw)
	end,
})

-- ── macro recording / search count (invisible with cmdheight=0) ─────────

local function recording()
	local reg = vim.fn.reg_recording()
	if reg == "" then
		return ""
	end
	return hl("StlRecording", "\u{f111} REC @" .. reg) -- nf-fa-circle
end

vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
	group = group,
	-- reg_recording() is still set during RecordingLeave, so redraw after
	callback = function()
		vim.schedule(redraw)
	end,
})

local function search()
	if vim.v.hlsearch == 0 then
		return ""
	end
	local ok, s = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
	if not ok or not s.total or s.total == 0 then
		return ""
	end
	local total = s.incomplete == 2 and ">" .. s.maxcount or tostring(s.total)
	return "\u{f002} " .. s.current .. "/" .. total -- nf-fa-search
end

-- ── assembly ────────────────────────────────────────────────────────────

local function join(parts, sep)
	local out = {}
	for _, p in ipairs(parts) do
		if p ~= "" then
			table.insert(out, p)
		end
	end
	return table.concat(out, sep)
end

function M.render()
	local sep = hl("StlMuted", "  \u{2502}  ")
	local left = join({
		mode(),
		" " .. hl("StlBold", file()),
		"%<" .. git(), -- truncate from here when the window is narrow
		recording(),
	}, "  ")
	local right = join({
		search(),
		diagnostics(),
		lsp(),
		join({ filetype(), file_size(), encoding() }, "  "),
		"%l:%c  %P",
	}, sep)
	return left .. "%=" .. right .. " "
end

_G.Statusline = M
vim.o.statusline = "%!v:lua.Statusline.render()"

return M
