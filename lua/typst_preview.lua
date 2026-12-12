-- 0=================================================0
--                  TYPST LIVE PREVIEW
-- 0=================================================0
-- Uses tinymist's built-in preview server (through the running LSP, so it
-- renders unsaved changes as you type) and opens it in the browser.
-- Clicking in the preview jumps to the source (window/showDocument).
--
--   :TypstPreview       start (or reopen) the preview for this file
--   :TypstPreviewStop   stop it
--   <leader>lp / <leader>lP   same, in typst buffers (in the LSP / code group)

local M = {}

-- buf -> { task_id, url }
local previews = {}

local function client_for(buf)
	return vim.lsp.get_clients({ bufnr = buf, name = "tinymist" })[1]
end

function M.start(buf)
	buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
	local existing = previews[buf]
	if existing then
		vim.ui.open(existing.url)
		return
	end
	local client = client_for(buf)
	if not client then
		vim.notify("tinymist is not attached to this buffer", vim.log.levels.WARN)
		return
	end
	local task_id = "nvim-" .. buf
	client:exec_cmd({
		title = "Typst preview",
		command = "tinymist.doStartPreview",
		arguments = {
			{
				"--task-id", task_id,
				"--refresh-style", "on-type",
				"--data-plane-host=127.0.0.1:0",
				"--no-open", -- opened below with vim.ui.open instead
				vim.api.nvim_buf_get_name(buf),
			},
		},
	}, { bufnr = buf }, function(err, result)
		if err or not (result and result.staticServerPort) then
			vim.notify("Typst preview failed: " .. (err and err.message or "no server"), vim.log.levels.ERROR)
			return
		end
		local url = "http://127.0.0.1:" .. result.staticServerPort
		previews[buf] = { task_id = task_id, url = url }
		vim.ui.open(url)
		vim.notify("Typst preview: " .. url)
	end)
end

function M.stop(buf)
	buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
	local p = previews[buf]
	if not p then
		return
	end
	previews[buf] = nil
	local client = client_for(buf)
	if client then
		client:exec_cmd({ title = "Stop Typst preview", command = "tinymist.doKillPreview", arguments = { p.task_id } }, { bufnr = buf })
	end
end

local group = vim.api.nvim_create_augroup("UserTypstPreview", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not client or client.name ~= "tinymist" then
			return
		end
		local buf = args.buf
		vim.api.nvim_buf_create_user_command(buf, "TypstPreview", function()
			M.start(buf)
		end, { desc = "Live preview in browser" })
		vim.api.nvim_buf_create_user_command(buf, "TypstPreviewStop", function()
			M.stop(buf)
		end, { desc = "Stop live preview" })
		vim.keymap.set("n", "<leader>lp", function()
			M.start(buf)
		end, { buffer = buf, desc = "Preview" })
		vim.keymap.set("n", "<leader>lP", function()
			M.stop(buf)
		end, { buffer = buf, desc = "Stop preview" })
	end,
})

-- forget previews when the buffer or server goes away
vim.api.nvim_create_autocmd({ "BufDelete", "LspDetach" }, {
	group = group,
	callback = function(args)
		if args.event == "BufDelete" then
			M.stop(args.buf)
		else
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client and client.name == "tinymist" then
				previews[args.buf] = nil
			end
		end
	end,
})

return M
