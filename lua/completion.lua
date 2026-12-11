-- 0=================================================0
--                     COMPLETION
-- 0=================================================0
-- blink.cmp. LSP capabilities are registered by blink itself, and its
-- windows use 'winborder' (rounded) like the other popups.
--
--   <Tab>        accept (first item if none selected) / next snippet field
--   <S-Tab>      previous snippet field
--   <C-n>/<C-p>  next / previous item      <C-y>  accept
--   <C-e>        cancel                    <C-space>  open menu / toggle docs
--   <C-f>/<C-b>  scroll docs               <C-k>  toggle signature help

require("blink.cmp").setup({
	keymap = {
		preset = "super-tab",
		["<C-y>"] = { "select_and_accept", "fallback" },
	},

	completion = {
		-- select the first item, but don't insert it until accepted
		list = { selection = { preselect = true, auto_insert = false } },

		menu = { max_height = 10 }, -- includes the border: 8 items

		documentation = {
			auto_show = true,
			auto_show_delay_ms = 100,
			window = {
				max_height = 12,
				-- under the menu (above it when the menu opens above the cursor),
				-- so it fits in a narrow editor
				direction_priority = {
					menu_south = { "s", "n" },
					menu_north = { "n", "s" },
				},
			},
		},
	},

	-- function signature while typing arguments
	signature = { enabled = true },

	sources = { default = { "lsp", "path", "snippets", "buffer" } },

	fuzzy = { implementation = "prefer_rust_with_warning" },
})
