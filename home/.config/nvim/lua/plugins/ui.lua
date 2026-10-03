return {
	{
		'nvim-tree/nvim-web-devicons',
	},

	{
		'folke/todo-comments.nvim',
		dependencies = { 'nvim-lua/plenary.nvim' },
		config = function()
			require('todo-comments').setup {}
		end,
	},

	{
		'echasnovski/mini.nvim',
		version = '*',
		config = function()
			require('mini.git').setup()
		end,
	},

	{
		'lukas-reineke/indent-blankline.nvim',
		config = function()
			require('ibl').setup {}
		end,
	},

	{
		'MunifTanjim/nui.nvim',
	},

	{
		'MeanderingProgrammer/render-markdown.nvim',
		dependencies = {
			'nvim-treesitter/nvim-treesitter',
			'nvim-tree/nvim-web-devicons'
		},
		opts = {},
	},

	{
		'xiyaowong/transparent.nvim',
		lazy = false,
		priority = 1000,
		config = function()
			require('transparent').setup {}
			vim.g.transparent_enabled = true
		end,
	},
}
