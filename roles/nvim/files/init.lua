-- ============================================================================
-- NEOVIM CONFIGURATION
-- Plugins are cloned by Ansible (dotfiles roles/nvim) into
-- ~/.local/share/nvim/site/pack/ansible/start/ — no plugin manager.
-- ============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Read by vim-tmux-navigator when it loads, so set it first
vim.g.tmux_navigator_no_mappings = 1

-- Load the start packages now so require() and :colorscheme can see them
vim.cmd("packloadall")

require("options")
require("plugins")
require("keymaps")  -- after plugins so plugin keymaps are available
require("lsp")      -- native LSP: ty + ruff (no plugins needed)
