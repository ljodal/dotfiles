local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " " -- Make sure to set `mapleader` before lazy so your mappings are correct

require("lazy").setup({
  "folke/which-key.nvim",
  -- Makes lua_ls understand the nvim lua API when editing this config
  { "folke/lazydev.nvim", ft = "lua", opts = {} },
  -- Nord color scheme
  {
    'nordtheme/vim',
    priority = 1000,
    config = function()
      vim.cmd.colorscheme 'nord'
    end,
  },
  -- Neo-tree file browser
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("neo-tree").setup({
        git_status = {
          symbols = {
            -- Change type
            added     = "", -- or "✚", but this is redundant info if you use git_status_colors on the name
            modified  = "", -- or "", but this is redundant info if you use git_status_colors on the name
            deleted   = "✖", -- this can only be used in the git_status source
            renamed   = "󰁕", -- this can only be used in the git_status source
            -- Status type
            untracked = "",
            ignored   = "",
            unstaged  = "󰄱",
            staged    = "",
            conflict  = "",
          }
        }
      })
    end
  },
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
      vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
    end
  },
  -- Git utils
  'tpope/vim-fugitive',
  -- GitHub utils
  'tpope/vim-rhubarb',
  -- Automatically detect tabsop and shiftwidth
  'tpope/vim-sleuth',
  -- Show file status in the sidebar
  'airblade/vim-gitgutter',
  -- Default configs (cmd, filetypes, root markers) for language servers.
  -- The servers themselves are enabled further down.
  'neovim/nvim-lspconfig',
  -- Autoformatting
  {
    'stevearc/conform.nvim',
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          -- Conform will run multiple formatters sequentially
          python = { "ruff_organize_imports", "ruff_format" },
          -- Only run the first available formatter
          javascript = { "prettierd", "prettier", stop_after_first = true },
        },
        format_on_save = {
          -- These options will be passed to conform.format()
          timeout_ms = 5000,
          lsp_format = "fallback",
        },
      })
    end,
  }
})

vim.wo.number = true     -- Always show line numbers
vim.o.mouse = 'a'        -- Enable mouse mode
vim.o.signcolumn = 'yes' -- Always show the signcolum (for git status)

--
-- Language servers
--
-- Uses the LSP client built into nvim (0.11+). Servers are not installed
-- automatically; install them with brew/rustup/pip. Only servers found on
-- PATH are enabled, so a missing one is silently skipped.
--
-- Default keymaps: K (hover), grn (rename), gra (code action),
-- grr (references), gri (implementation), gO (symbols), <C-]> (definition)
--

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

-- Python: ruff does the linting, pylsp does completion, navigation and mypy.
-- Both are expected to be installed in the virtualenv of each project
-- (pylsp together with pylsp-mypy), so the project decides the versions.
vim.lsp.config('pylsp', {
  settings = {
    pylsp = {
      plugins = {
        mypy = { enabled = true },
        flake8 = { enabled = false },
        autopep8 = { enabled = false },
        mccabe = { enabled = false },
        pycodestyle = { enabled = false },
        pyflakes = { enabled = false },
        yapf = { enabled = false },
      },
    },
  },
})

-- Server name -> executable
local servers = {
  lua_ls = 'lua-language-server',
  pylsp = 'pylsp',
  ruff = 'ruff',
  clangd = 'clangd',
  rust_analyzer = 'rust-analyzer',
  sourcekit = 'sourcekit-lsp',
}

for name, executable in pairs(servers) do
  if vim.fn.executable(executable) == 1 then
    vim.lsp.enable(name)
  end
end

--
-- Completion
--
-- Built-in LSP completion. The menu opens automatically on the trigger
-- characters of the server (e.g. "."), or manually with <C-x><C-o>.
-- <C-n>/<C-p> to select, <C-y> to accept.
--

vim.o.completeopt = 'menuone,noselect,popup'

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})
