-- ============================================================================
-- PLUGINS
-- Ansible clones them (versions pinned in roles/nvim/defaults/main.yml); this
-- file only configures them. Everything loads at startup.
-- ============================================================================

local map = vim.keymap.set

-- ==========================================================================
-- Color Scheme: Everforest
-- ==========================================================================
vim.g.everforest_background = "hard"
vim.g.everforest_enable_italic = 1
vim.g.everforest_disable_italic_comment = 0
vim.g.everforest_better_performance = 1
vim.g.everforest_transparent_background = 2

vim.cmd.colorscheme("everforest")

-- Everforest Dark Hard palette
local c = {
  comment = "#859289",
  grey0   = "#7a8478",
  aqua    = "#83c092",
  fg      = "#d3c6aa",
  blue    = "#7fbbb3",
  green   = "#a7c080",
  red     = "#e67e80",
}

vim.api.nvim_set_hl(0, "Comment",      { fg = c.comment, italic = true })
vim.api.nvim_set_hl(0, "LineNr",       { fg = c.grey0 })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = c.aqua, bold = true })
vim.api.nvim_set_hl(0, "MatchParen",   { fg = c.aqua, bold = true , underline = true})

-- Neo-tree git status
vim.api.nvim_set_hl(0, "NeoTreeGitAdded",     { fg = c.green })
vim.api.nvim_set_hl(0, "NeoTreeGitModified",  { fg = c.blue })
vim.api.nvim_set_hl(0, "NeoTreeGitDeleted",   { fg = c.red })
vim.api.nvim_set_hl(0, "NeoTreeGitConflict",  { fg = c.red, bold = true })
vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", { fg = c.grey0 })

-- ==========================================================================
-- Navigation
-- ==========================================================================

-- Seamless vim/tmux pane navigation with Ctrl+hjkl
-- (vim.g.tmux_navigator_no_mappings is set in init.lua, before it loads)
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>")
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>")
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>")
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>")

-- File tree: replaces NERDTree. Same <leader>n toggle.
require("neo-tree").setup({
  filesystem = {
    filtered_items = {
      visible = true,
      hide_dotfiles = false,
      hide_gitignored = false,
      hide_by_name = { ".git", "__pycache__", "node_modules", ".egg-info" },
    },
    follow_current_file = { enabled = true },
  },
  window = { width = 30 },
})
map("n", "<leader>n", ":Neotree toggle<CR>", { desc = "Toggle file tree" })

-- Code outline: replaces Tagbar. LSP-aware, no ctags needed. Same <leader>t.
require("aerial").setup({
  autoscroll = "nearest",
  autojump = true,
  close_automatic_events = { "unfocus" },
  layout = { default_direction = "right" },
})
map("n", "<leader>t", ":AerialToggle right<CR>", { desc = "Toggle code outline" })

-- ==========================================================================
-- Fuzzy Finder: replaces fzf.vim. Same keybindings.
-- ==========================================================================
local telescope = require("telescope")
telescope.setup({
  defaults = {
    layout_config = { width = 0.9, height = 0.6 },
    preview = { treesitter = false },
    file_ignore_patterns = { "^.git/", "__pycache__/", "node_modules/" },
    vimgrep_arguments = {
      "rg", "--color=never", "--no-heading", "--with-filename",
      "--line-number", "--column", "--smart-case",
      "--follow", "--glob=!.git/*",
    },
  },
  pickers = {
    find_files = {
      find_command = {
        "git", "ls-files", "--cached", "--others", "--exclude-standard",
      },
      hidden = true,
    },
  },
})
telescope.load_extension("fzf")

map("n", "<leader>f", ":Telescope find_files<CR>",                { desc = "Find files" })
map("n", "<C-p>",     ":Telescope find_files<CR>",                { desc = "Find files" })
map("n", "<leader>b", ":Telescope buffers<CR>",                   { desc = "Buffers" })
map("n", "<leader>g", ":Telescope live_grep<CR>",                 { desc = "Live grep" })
map("n", "<leader>/", ":Telescope current_buffer_fuzzy_find<CR>", { desc = "Buffer search" })
map("n", "<leader>s", ":Telescope lsp_workspace_symbols<CR>",     { desc = "Workspace symbols" })

-- ==========================================================================
-- Completion
-- ==========================================================================
require("blink.cmp").setup({
  keymap = {
    preset    = "enter",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    ["<C-u>"] = { "scroll_documentation_up",   "fallback" },
    ["<C-d>"] = { "scroll_documentation_down", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    list = {
        selection = { preselect = false, auto_insert = true },
    },
  },
  -- Use the library Ansible builds with cargo; never download a prebuilt one
  fuzzy = { prebuilt_binaries = { download = false } },
  sources = {
    default = { "lsp", "path", "buffer" },
    providers = {
      lsp = {
        -- Float kwargs (label ends with '=') to the top of the list
        transform_items = function(_, items)
          for _, item in ipairs(items) do
            if item.label:match("=$") then
              item.score_offset = (item.score_offset or 0) + 10
            end
          end
          return items
        end,
      },
    },
  },
})

-- ==========================================================================
-- Editing
-- ==========================================================================

-- Commenting: replaces vim-commentary. Same gc / <C-_> bindings.
require("Comment").setup()
local comment_api = require("Comment.api")
-- Ctrl+/ (terminals send Ctrl+_ for Ctrl+/)
map("n", "<C-_>", comment_api.toggle.linewise.current,
  { noremap = true, silent = true })
map("v", "<C-_>",
  "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<CR>",
  { noremap = true, silent = true })

-- Surround: replaces vim-surround. Same ys/cs/ds bindings.
require("nvim-surround").setup({})

-- Git: vim-fugitive (:Git / :G) needs no setup.

-- ==========================================================================
-- Minimap: replaces minimap.vim. Pure Lua, no binary needed.
-- ==========================================================================
local minimap = require("mini.map")
minimap.setup({
  integrations = {
    minimap.gen_integration.builtin_search(),
    minimap.gen_integration.diagnostic(),
  },
  symbols = {
    encode = minimap.gen_encode_symbols.dot("4x2"),
  },
  window = {
    width = 10,
    winblend = 15,
  },
})
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function() minimap.open() end,
})
map("n", "<leader>m", minimap.toggle, { desc = "Toggle minimap" })

-- ==========================================================================
-- Statusline
-- ==========================================================================
require("lualine").setup({
  options = {
    theme = "everforest",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "filetype", "encoding" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- ==========================================================================
-- Claude Code
-- ==========================================================================
require("claudecode").setup()

map("n", "<leader>ac", "<cmd>ClaudeCode<cr>",               { desc = "Toggle Claude" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>",          { desc = "Focus Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>",      { desc = "Resume Claude" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>",    { desc = "Continue Claude" })
map("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>",    { desc = "Select Claude model" })
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>",          { desc = "Add current buffer" })
map("v", "<leader>as", "<cmd>ClaudeCodeSend<cr>",           { desc = "Send to Claude" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>",     { desc = "Accept diff" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",       { desc = "Deny diff" })

-- In file trees, <leader>as adds the file under the cursor
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw" },
  callback = function(ev)
    map("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", { buffer = ev.buf, desc = "Add file" })
  end,
})
