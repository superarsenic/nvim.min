-- 0=================================================0
--                       KEYMAPS
-- 0=================================================0
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- better movement in wrapped text
vim.keymap.set("n", "j", function()
	return vim.v.count == 0 and "gj" or "j"
end, { expr = true, silent = true, desc = "Down (wrap-aware)" })
vim.keymap.set("n", "k", function()
	return vim.v.count == 0 and "gk" or "k"
end, { expr = true, silent = true, desc = "Up (wrap-aware)" })

vim.keymap.set("n", "<leader>c", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

vim.keymap.set("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

vim.keymap.set("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split window horizontally" })
vim.keymap.set("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })

vim.keymap.set("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })

vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines and keep cursor position" })

vim.keymap.set("n", "<leader>pa", function() -- show file path
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	print("file:", path)
end, { desc = "Copy full file path" })


vim.keymap.set("n", "<leader>o", "<cmd>update<CR><cmd>source<CR>", { desc = "Save and source current file" })
vim.keymap.set("n", "<leader>w", "<cmd>write<CR>", { desc = "Write" })
vim.keymap.set("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })
vim.keymap.set("n", "<leader>f", "<cmd>Pick files<CR>", { desc = "Pick files" })
vim.keymap.set("n", "<leader>h", "<cmd>Pick help<CR>", { desc = "Pick help" })
vim.keymap.set("n", "<leader>g", "<cmd>Pick grep_live<CR>", { desc = "Grep (live)" })
vim.keymap.set("n", "<leader>bb", "<cmd>Pick buffers<CR>", { desc = "Pick buffers" })
vim.keymap.set("n", "<leader>r", "<cmd>Pick resume<CR>", { desc = "Resume last picker" })
-- more pickers from mini.extra
vim.keymap.set("n", "<leader>pd", "<cmd>Pick diagnostic<CR>", { desc = "Diagnostics" })
vim.keymap.set("n", "<leader>ps", "<cmd>Pick lsp scope='document_symbol'<CR>", { desc = "Symbols (file)" })
vim.keymap.set("n", "<leader>pS", "<cmd>Pick lsp scope='workspace_symbol'<CR>", { desc = "Symbols (workspace)" })
vim.keymap.set("n", "<leader>pg", "<cmd>Pick git_hunks<CR>", { desc = "Git changes" })
vim.keymap.set("n", "<leader>pk", "<cmd>Pick keymaps<CR>", { desc = "Keymaps" })
vim.keymap.set("n", "<leader>e", "<cmd>Oil<CR>", { desc = "Explore" })
vim.keymap.set("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
vim.keymap.set({ "n", "x" }, "<leader>d", '"+d', { desc = "Delete to clipboard" })

-- WRAP
vim.keymap.set("x", '<leader>"', '<Esc>`>a"<Esc>`<i"', { desc = 'Wrap selection in " "' })
vim.keymap.set("x", "<leader>'", "<Esc>`>a'<Esc>`<i'", { desc = "Wrap selection in ' '" })
vim.keymap.set("x", '<leader>{', '<Esc>`>a}<Esc>`<i{', { desc = "Wrap selection in { }" })
vim.keymap.set("x", '<leader>(', '<Esc>`>a)<Esc>`<i(', { desc = "Wrap selection in ( )" })
vim.keymap.set("x", '<leader><', '<Esc>`>a><Esc>`<i<', { desc = "Wrap selection in < >" })

-- leave terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- auto-pairs in insert mode are handled by mini.pairs (see init.lua)
