-- BASIC
require("keymap")
require("statusline")
require("autocmd")

vim.opt.termguicolors = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.wrap = false
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.opt.expandtab = true   -- use spaces instead of tabs
vim.opt.smartindent = true -- smart auto-indent
vim.opt.autoindent = true  -- copy indent from current line
vim.o.swapfile = false
vim.o.winborder = "rounded" -- floats: pickers, hover, diagnostics, oil, mason
vim.o.pumborder = "rounded" -- completion menu
vim.o.laststatus = 3
vim.o.cmdheight = 0

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.showmatch = true
vim.opt.showmode = false

vim.opt.redrawtime = 10000 -- increase neovim redraw tolerance
vim.opt.maxmempattern = 20000 -- increase max memory

-- rebuild treesitter parsers whenever nvim-treesitter is updated
-- (must be defined before vim.pack.add)
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == "nvim-treesitter" and kind == "update" then
            if not ev.data.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            vim.cmd("TSUpdate")
        end
    end,
})

vim.pack.add({
    -- colorschemes
    { src = "https://github.com/nyoom-engineering/oxocarbon.nvim" },
    { src = "https://github.com/vague-theme/vague.nvim.git"},
    { src = "https://github.com/alljokecake/naysayer-theme.nvim"},

    -- other
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/echasnovski/mini.pick" },
    { src = "https://github.com/echasnovski/mini.pairs" },
    { src = "https://github.com/folke/which-key.nvim" },

    -- treesitter / lsp / formatting
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
    { src = "https://github.com/stevearc/conform.nvim" },
})

require("mini.pick").setup()
require("mini.pairs").setup()
require("oil").setup()
require("which-key").setup({ win = { border = vim.o.winborder } })

require("treesitter")
require("lsp")
require("format")
require("typst_preview")

-- tether: per-project file list (local plugin, developed in ~/dev/tether.nvim)
vim.opt.rtp:prepend(vim.fn.expand("~/dev/tether.nvim"))
local tether = require("tether")
vim.keymap.set("n", "<leader>a", tether.add, { desc = "Tether: add file" })
vim.keymap.set("n", "<leader>m", tether.toggle_menu, { desc = "Tether: menu" })
for i = 1, 4 do
    vim.keymap.set("n", "<leader>" .. i, function() tether.select(i) end, { desc = "Tether: file " .. i })
end

vim.cmd("colorscheme vague")

