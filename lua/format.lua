-- 0=================================================0
--                     FORMATTING
-- 0=================================================0
-- Filetypes not listed fall back to the LSP's formatter (e.g. svelte, which
-- bundles prettier-plugin-svelte, and typst via tinymist's typstyle).

local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "ruff_organize_imports", "ruff_format" },
		c = { "clang_format" },
		cpp = { "clang_format" },
		odin = { "odinfmt" },
		go = { "goimports", "gofmt" },
		rust = { "rustfmt" },
		sh = { "shfmt" },
		bash = { "shfmt" },
		javascript = { "prettierd" },
		javascriptreact = { "prettierd" },
		typescript = { "prettierd" },
		typescriptreact = { "prettierd" },
		json = { "prettierd" },
		jsonc = { "prettierd" },
		toml = { "taplo" },
	},
	default_format_opts = { lsp_format = "fallback" },
	format_on_save = function(buf)
		if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then
			return
		end
		return { timeout_ms = 2000 }
	end,
})

vim.keymap.set({ "n", "x" }, "<leader>lf", function()
	conform.format({ async = true })
end, { desc = "Format buffer/selection" })

vim.api.nvim_create_user_command("FormatToggle", function(opts)
	if opts.bang then
		vim.b.disable_autoformat = not vim.b.disable_autoformat
		print("format on save (buffer): " .. (vim.b.disable_autoformat and "off" or "on"))
	else
		vim.g.disable_autoformat = not vim.g.disable_autoformat
		print("format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
	end
end, { bang = true, desc = "Toggle format on save (! = this buffer only)" })
