vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
--vim.g.gitblame_enabled = 0

require 'system_id'
require 'opts'
require 'basic_keys'
require 'session_management'
require 'lazycfg'

require 'mycpp'
require 'clangd_restart'
require 'markdown'
require 'myxml'
require 'quickfix'
require 'copy_line_number'
 
require('custom.lsp_current_function')

require 'local_configs'
if SYSTEM_ID.zephyr then
  require 'local_zephyr_config'
end

-- [[ Highlight on yank ]]
-- See `:help vim.highlight.on_yank()`
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

vim.keymap.set('n', '<leader>gr', ':!git fetch && git rebase origin/master<cr>', { desc = "Fetch-and-rebase" })
vim.keymap.set('n', '<leader>gcm', ':!git checkout master<cr>', { desc = "Checkout master" })
vim.keymap.set('n', '<leader>gcd', ':!git checkout DimaExp<cr>', { desc = "Checkout DimaExp" })
vim.keymap.set('n', '<leader>gmff', ':!git merge --ff-only DimaExp<cr>', { desc = "Merge fast-forward from DimaExp" })
vim.keymap.set('n', '<leader>gp', ':!git push<cr>', { desc = "Git Push" })
vim.keymap.set('n', '<leader>gb', ':G blame<cr>', { desc = "Git Blame" })
vim.keymap.set('n', '<leader>ghb', ':!perl tools/beautify/beautify.pl -git<cr>', { desc = "Git pre-commit beautify -git" })
vim.keymap.set('n', '<leader>ghB', ':!perl tools/beautify/beautify.pl -git -gitcached<cr>', { desc = "Git pre-commit beautify -git cached" })
vim.keymap.set('n', '<leader>ggp', ':!.\\tools\\generate_projects\\generate_projects.exe no-pch force<cr>', { desc = "Generate Projects" })
vim.keymap.set('n', '<leader><leader>g', ':Neogit<cr>', { desc = "Neogit" })
-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et

--[[
/home/theorlangur/myapps/rust/format-column-rs/target/release/format-columns 
--seps "," //separators
--exclude "1{}" //ignore from column analysis anything that's inside {} already at first level
--exclude "1()" //ignore from column analysis anything that's inside () already at first level
--line_start_to_ignore "//" //ignore lines starting with //
--align "left" //column alignment (separators are still at column boundaries)
--fill " " //character to fill
]]
vim.keymap.set('v', '<leader>ob', ':!/home/theorlangur/myapps/rust/format-column-rs/target/release/format-columns --seps "," --exclude "1{}" --exclude "1()" --line_start_to_ignore "//" --align "left" --fill " "<cr>')

vim.lsp.enable({'clangd', 'lua_ls', 'rust_analyzer'})

-- vim.opt.packpath:prepend(vim.fn.stdpath('data') .. '/site')
-- require('pack.opencode')

-- Ukrainian keyboard layout: keymap equivalents + built-in normal-mode keys
require 'ukrainian_keys'
