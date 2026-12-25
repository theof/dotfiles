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

-- The org files also change from the phone (Orgzly). Neovim compares with the disk only on
-- saving; do it too on coming back to the window or pausing. A file without edits here reloads.
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
  pattern = '*.org',
  command = "if getcmdwintype() == '' | checktime | endif",
})
-- Save in place: by default Neovim may rename the old file and write a new one, and then
-- davfs2 cannot tell that the server's version changed, and overwrites it.
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  pattern = '*.org',
  command = 'setlocal backupcopy=yes',
})
-- One with edits gets a message, not Neovim's question: a key typed at that moment would
-- answer it, and "l" loads the file over the edits. Saving still asks.
vim.api.nvim_create_autocmd('FileChangedShell', {
  pattern = '*.org',
  callback = function(ev)
    if vim.v.fcs_reason ~= 'conflict' then vim.v.fcs_choice = 'ask' return end
    vim.v.fcs_choice = ''
    vim.notify(vim.fs.basename(ev.file) .. ' changed elsewhere. :e! takes that version, :w asks',
      vim.log.levels.WARN)
  end,
})
