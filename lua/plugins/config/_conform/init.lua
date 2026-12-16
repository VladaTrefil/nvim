local conform_ok, conform = pcall(require, 'conform')

if not conform_ok then
	vim.notify('Conform not found', vim.log.levels.ERROR)
	return
end

local ignore_filetypes = { 'sass' }
local ignore_paths = { 'Gemfile.lock', '.min.', '/node_modules/' }
local disable_autoformat = false

local utils = require('core.utils')

local rubocop = require('plugins.config._conform.rubocop')
local stylua = require('plugins.config._conform.stylua')
local formatters = {
	prettier = {
		prepend_args = {
			'--config-precedence',
			'file-override',
			'--single-quote',
		},
	},
	stylelint = {
		prepend_args = function(_, ctx)
			return require('plugins.config.stylelint').args(ctx.filename)
		end,
	},
	shfmt = {
		append_args = {
			'-i',
			'2',
		},
	},
	rubocop = rubocop,
	stylua = stylua,
	trim_whitespace = {
		disabled_filetypes = { 'eruby' },
	},
}

local autoformat_opts = {
	timeout_ms = 3000,
	lsp_fallback = true,
}

vim.g.disable_autoformat = disable_autoformat

local format_on_save = function(bufnr)
	local bufname = vim.api.nvim_buf_get_name(bufnr)

	local ignored_path = false
	for _, path in ipairs(ignore_paths) do
		if bufname:match(path) then
			ignored_path = true
		end
	end

	if
		vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype)
		or ignored_path
		or vim.g.disable_autoformat
		or vim.b[bufnr].disable_autoformat
		or utils.filesize_kb() > 128
	then
		return false
	end

	if vim.bo[bufnr].filetype == 'svg' then
		utils.autoindent(bufnr)
	end

	return autoformat_opts
end

conform.setup({
	notify_no_formatters = false,
	formatters_by_ft = {
		lua = { 'stylua' },
		ruby = { 'rubocop' },
		python = { 'isort', 'black' },
		-- sass = { 'prettier' },
		scss = { 'prettier' },
		javascript = { 'standardjs' },
		javascriptreact = { 'standardjs' },
		typescript = { 'standardjs' },
		typescriptreact = { 'standardjs' },
		json = { 'prettier' },
		sh = { 'shfmt' },
		yaml = { 'prettier' },
		c = { 'clang-format' },
		['_'] = { 'trim_whitespace' },
	},
	formatters = formatters,
	log_level = vim.log.levels.DEBUG,
	format_on_save = format_on_save,
})
