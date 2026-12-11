-- 0=================================================0
--                     STATUSLINE
-- 0=================================================0
-- With laststatus=3 there is a single global statusline, so it is set once.

local group = vim.api.nvim_create_augroup("UserStatusline", { clear = true })

-- Git branch of the current file's directory, looked up asynchronously and
-- cached per buffer (refreshed on BufEnter / FocusGained / after writes).
local function update_branch(buf)
	if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
		return
	end
	local name = vim.api.nvim_buf_get_name(buf)
	local dir = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
	if not dir or not vim.uv.fs_stat(dir) then
		return
	end
	vim.system({ "git", "branch", "--show-current" }, { cwd = dir, text = true }, function(res)
		local branch = res.code == 0 and vim.trim(res.stdout or "") or ""
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(buf) then
				vim.b[buf].git_branch = branch
				vim.cmd.redrawstatus()
			end
		end)
	end)
end

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "BufWritePost" }, {
	group = group,
	callback = function(args)
		update_branch(args.buf)
	end,
})

local function git_branch()
	local branch = vim.b.git_branch
	if branch and branch ~= "" then
		return " \u{e725} " .. branch .. " " -- nf-dev-git_branch
	end
	return ""
end

local icons = {
	lua = "\u{e620} ", -- nf-dev-lua
	python = "\u{e73c} ", -- nf-dev-python
	javascript = "\u{e74e} ", -- nf-dev-javascript
	typescript = "\u{e628} ", -- nf-dev-typescript
	javascriptreact = "\u{e7ba} ",
	typescriptreact = "\u{e7ba} ",
	html = "\u{e736} ", -- nf-dev-html5
	css = "\u{e749} ", -- nf-dev-css3
	scss = "\u{e749} ",
	json = "\u{e60b} ", -- nf-dev-json
	markdown = "\u{e73e} ", -- nf-dev-markdown
	vim = "\u{e62b} ", -- nf-dev-vim
	sh = "\u{f489} ", -- nf-oct-terminal
	bash = "\u{f489} ",
	zsh = "\u{f489} ",
	rust = "\u{e7a8} ", -- nf-dev-rust
	go = "\u{e724} ", -- nf-dev-go
	c = "\u{e61e} ", -- nf-dev-c
	cpp = "\u{e61d} ", -- nf-dev-cplusplus
	java = "\u{e738} ", -- nf-dev-java
	php = "\u{e73d} ", -- nf-dev-php
	ruby = "\u{e739} ", -- nf-dev-ruby
	swift = "\u{e755} ", -- nf-dev-swift
	kotlin = "\u{e634} ",
	dart = "\u{e798} ",
	elixir = "\u{e62d} ",
	haskell = "\u{e777} ",
	sql = "\u{e706} ",
	yaml = "\u{f481} ",
	toml = "\u{e615} ",
	xml = "\u{f05c} ",
	dockerfile = "\u{f308} ", -- nf-linux-docker
	gitcommit = "\u{f418} ", -- nf-oct-git_commit
	gitconfig = "\u{f1d3} ", -- nf-fa-git
	vue = "\u{f0844} ", -- nf-md-vuejs
	svelte = "\u{e697} ",
	astro = "\u{e6b3} ", -- nf-seti-astro
}

local function file_type()
	local ft = vim.bo.filetype
	if ft == "" then
		return " \u{f15b} " -- nf-fa-file_o
	end
	return (icons[ft] or " \u{f15b} ") .. ft
end

local function file_size()
	local size = vim.fn.getfsize(vim.fn.expand("%"))
	if size < 0 then
		return ""
	end
	local size_str
	if size < 1024 then
		size_str = size .. "B"
	elseif size < 1024 * 1024 then
		size_str = string.format("%.1fK", size / 1024)
	else
		size_str = string.format("%.1fM", size / 1024 / 1024)
	end
	return " \u{f016} " .. size_str .. " " -- nf-fa-file_o
end

local modes = {
	n = " \u{f121}  NORMAL",
	i = " \u{f11c}  INSERT",
	v = " \u{f0168} VISUAL",
	V = " \u{f0168} V-LINE",
	["\22"] = " \u{f0168} V-BLOCK",
	c = " \u{f120} COMMAND",
	s = " \u{f0c5} SELECT",
	S = " \u{f0c5} S-LINE",
	["\19"] = " \u{f0c5} S-BLOCK",
	R = " \u{f044} REPLACE",
	r = " \u{f044} REPLACE",
	["!"] = " \u{f489} SHELL",
	t = " \u{f120} TERMINAL",
}

local function mode_icon()
	local mode = vim.fn.mode()
	return modes[mode] or (" \u{f059} " .. mode)
end

_G.Statusline = {
	mode_icon = mode_icon,
	git_branch = git_branch,
	file_type = file_type,
	file_size = file_size,
}

-- The colorscheme clears custom highlight groups, so re-apply after each one.
local function set_hl()
	vim.api.nvim_set_hl(0, "StatusLineBold", { bold = true })
end
set_hl()
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_hl })

vim.o.statusline = table.concat({
	"  ",
	"%#StatusLineBold#",
	"%{v:lua.Statusline.mode_icon()}",
	"%#StatusLine#",
	" \u{e0b1} %f %h%m%r", -- nf-pl-left_soft_divider
	"%{v:lua.Statusline.git_branch()}",
	"\u{e0b1} ",
	"%{v:lua.Statusline.file_type()}",
	" \u{e0b1} ",
	"%{v:lua.Statusline.file_size()}",
	"%=", -- right-align everything after this
	" %l:%c ", -- line:col
})
