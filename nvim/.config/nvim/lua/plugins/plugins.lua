return {
    {
        'nvim-treesitter/nvim-treesitter',
        branch = 'main',
        lazy = false,
        build = ':TSUpdate',
        config = function()
            vim.api.nvim_create_autocmd('FileType', {
                callback = function(ev)
                    local lang = vim.treesitter.language.get_lang(ev.match)
                    local available = require('nvim-treesitter').get_available()
                    if not vim.tbl_contains(available, lang) then
                        return
                    end
                    local installed = require('nvim-treesitter').get_installed()
                    if not vim.tbl_contains(installed, lang) then
                        require('nvim-treesitter').install(lang):wait()
                    end
                    vim.treesitter.start()
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end,
            })
        end,
    },
    {
        "catgoose/nvim-colorizer.lua",
        event = "BufReadPre",
        opts = {},
    },
    {
        'nvim-telescope/telescope.nvim', version = '*',
        dependencies = {
            'nvim-lua/plenary.nvim',
            -- optional but recommended
            { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
        }
    },
	{
		"neovim/nvim-lspconfig"
	},
	{
		"mason-org/mason.nvim",
		opts = {}
	},
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {},
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
		},
		config = function(_, opts)
			require('mason-lspconfig').setup(opts)

			-- Servers only define root_markers (project files/dirs to search for
			-- upward from the buffer). When none are found, Nvim leaves root_dir
			-- nil and most configs never start. Fall back to the buffer's own
			-- directory so a standalone file (no project) still gets LSP.
			local function root_dir_with_fallback(markers)
				return function(bufnr, on_dir)
					local root = vim.fs.root(bufnr, markers)
					on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
				end
			end

			vim.lsp.config('*', {
				root_dir = root_dir_with_fallback({ '.git' }),
			})

			-- vtsls defines its own root_dir (ignores the '*' default above) and
			-- falls back to Nvim's cwd instead of the file's directory, which is
			-- wrong for a file opened standalone from an unrelated cwd.
			vim.lsp.config('vtsls', {
				root_dir = root_dir_with_fallback({
					'package.json', 'tsconfig.json', 'jsconfig.json',
					'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml',
					'bun.lockb', 'bun.lock', '.git',
				}),
			})
		end,
	},
	{
		'jmbuhr/otter.nvim',
		dependencies = { 'nvim-treesitter/nvim-treesitter' },
		ft = { 'html' },
		opts = {},
		config = function(_, opts)
			require('otter').setup(opts)

			-- Attach the LSP for embedded <script> (javascript) blocks in
			-- html files via otter's synced virtual buffer.
			vim.api.nvim_create_autocmd('FileType', {
				pattern = 'html',
				callback = function()
					require('otter').activate({ 'javascript' })
				end,
			})
		end,
	}
}
