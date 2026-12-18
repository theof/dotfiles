set nocompatible
" Before any mapping that uses <Leader>
let mapleader = " "
filetype off
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin()

Plugin 'VundleVim/Vundle.vim'
Plugin 'pangloss/vim-javascript'
if !has('nvim')  " Neovim uses nvim-orgmode instead (nvim/init.lua)
	Plugin 'jceb/vim-orgmode'
endif
Plugin 'posva/vim-vue'
Plugin 'dense-analysis/ale'
Plugin 'rust-lang/rust.vim'
Plugin 'tpope/vim-fugitive'
Plugin 'tpope/vim-speeddating'
Plugin 'vim-airline/vim-airline'
Plugin 'vim-airline/vim-airline-themes'
Plugin 'morhetz/gruvbox'
Plugin 'stykhomyrov/vim-glsl'

call vundle#end()

let g:gruvbox_italic=1
silent! colorscheme gruvbox
set bg=dark

filetype plugin indent on

syntax on

"More useful backspace behavior
set backspace=indent,eol,start

"Better search
set ignorecase
set smartcase
set incsearch
set showmatch
set hlsearch

""Use statusbar on all windows
set laststatus=2


" Hide the default mode text (e.g. -- INSERT -- below the statusline)
set noshowmode

set nu
set foldmethod=syntax
" Closed folds: one colour for the whole line (Vim draws no syntax colours there),
" so a bold heading colour on a faint bar
hi Folded ctermfg=214 ctermbg=237 cterm=bold
" Remember folds (and cursor) per file. Views still save fold options (foldmethod…):
" if a file's folding goes wrong, delete its view in ~/.vim/view
set viewoptions=folds,cursor
set colorcolumn=80

" Default indent: tabs, 4 wide. Filetype plugins (Rust, YAML...) still apply their own style.
set tabstop=4 shiftwidth=4 noexpandtab

" One group, cleared first, so re-sourcing this file doesn't duplicate autocmds
augroup vimrc
	autocmd!
	autocmd BufNewFile,BufRead *.vs,*.fs setlocal filetype=glsl
	autocmd FileType python setlocal tabstop=4 shiftwidth=4 expandtab
	autocmd FileType javascript,javascriptreact setlocal tabstop=2 shiftwidth=2 noexpandtab
	autocmd FileType vue setlocal tabstop=2 shiftwidth=2 expandtab
	autocmd FileType rust setlocal colorcolumn=100
	autocmd BufWinLeave * if &buftype ==# '' && expand('%') !=# '' | silent! mkview | endif
	autocmd BufWinEnter * if &buftype ==# '' && expand('%') !=# '' | silent! loadview | endif
augroup END

""netrw
let g:netrw_banner=0
let g:netrw_liststyle = 3

"" Split settings
set splitbelow
set splitright

let g:ale_c_build_dir_names = ['build', 'release']

nmap <silent> <C-k> <Plug>(ale_previous_wrap)
nmap <silent> <C-j> <Plug>(ale_next_wrap)

" ALE navigation; go-to-definition opens in a new tab
" These ALE commands ignore a buffer's ale_enabled, so fall back to Vim's own keys where ALE is off
nmap <silent> <expr> gd get(b:, 'ale_enabled', 1) ? '<Plug>(ale_go_to_definition_in_tab)' : 'gd'
nmap <silent> <expr> gr get(b:, 'ale_enabled', 1) ? '<Plug>(ale_find_references)' : 'gr'
nmap <silent> <expr> K get(b:, 'ale_enabled', 1) ? '<Plug>(ale_hover)' : 'K'
let g:rustfmt_autosave = 1
let g:ale_linters = {'rust': ['analyzer', 'cargo']}
" ALE runs project code (cargo build scripts, the project's own eslint):
" only enable it for files under ~/projects. Matched on the path as opened: a file
" inside ~/projects opened through a symlink from elsewhere counts as outside (ALE off).
let g:ale_pattern_options = {'^\(' . escape(expand('~/projects/'), '.\') . '\)\@!': {'ale_enabled': 0, 'ale_completion_enabled': 0}}
let g:ale_hover_to_floating_preview = 1
let g:ale_completion_enabled = 1
let g:airline_powerline_fonts = 1
