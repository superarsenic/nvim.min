-- 0=================================================0
--                       UPDATE
-- 0=================================================0
-- Everything tracks the newest version: the plugin lock file isn't kept in
-- git, so a fresh install gets the latest of everything; :Update brings an
-- existing install up to date.
--
--   :Update   update mason tools and treesitter parsers (in the background),
--             then plugins: vim.pack shows what changes, :w applies, :q cancels
--   :Update!  same, but apply the plugin updates without asking

vim.api.nvim_create_user_command("Update", function(opts)
	vim.cmd("MasonToolsUpdate")
	vim.cmd("TSUpdate")
	vim.pack.update(nil, { force = opts.bang })
end, { bang = true, desc = "Update plugins, mason tools and treesitter parsers" })
