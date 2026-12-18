-- Neovim (trial, 2026-12): reuse the Vim setup, then add what only Neovim has.
vim.opt.runtimepath:prepend(vim.fn.expand('~/.vim'))
vim.opt.runtimepath:append(vim.fn.expand('~/.vim/after'))
vim.o.packpath = vim.o.runtimepath
vim.cmd.source('~/.vimrc')

-- Org: nvim-orgmode needs Neovim >= 0.12. Agenda reads only the top-level files:
-- ~/nextcloud is a network mount, a recursive glob is slow.
vim.pack.add({ 'https://github.com/nvim-orgmode/orgmode' })
require('orgmode').setup({
  org_agenda_files = '~/nextcloud/org/*.org',
  org_default_notes_file = '~/nextcloud/org/Inbox.org',
  org_todo_keywords = { 'TODO', 'NEXT', '|', 'DONE', 'CNCL' },  -- as in Spacemacs
})
