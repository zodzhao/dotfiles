" ==============================================================================
" Vim configuration (cross-platform: macOS & Linux/Ubuntu)
" ==============================================================================

set nocompatible
set encoding=utf-8
set hidden
set backspace=indent,eol,start

" ------------------------------------------------------------------------------
" Plugins (vim-plug)
" ------------------------------------------------------------------------------
if filereadable(expand('~/.vim/autoload/plug.vim'))
  call plug#begin('~/.vim/plugged')

  Plug 'tpope/vim-sensible'
  Plug 'vim-airline/vim-airline'
  Plug 'vim-airline/vim-airline-themes'
  Plug 'lifepillar/vim-solarized8'
  Plug 'junegunn/seoul256.vim'
  Plug 'preservim/nerdtree'
  Plug 'Xuyuanp/nerdtree-git-plugin'
  Plug 'dense-analysis/ale'
  Plug 'ajh17/VimCompletesMe'
  Plug 'junegunn/rainbow_parentheses.vim', { 'for': ['scheme', 'lisp', 'clojure'] }
  Plug 'preservim/tagbar'
  Plug 'tpope/vim-fugitive'
  Plug 'tpope/vim-surround'

  call plug#end()
endif

" ------------------------------------------------------------------------------
" Plugin settings
" ------------------------------------------------------------------------------
" NERDTree: open automatically when starting Vim with no file arguments
augroup NerdTreeConfig
  autocmd!
  autocmd StdinReadPre * let s:std_in = 1
  autocmd VimEnter * if argc() == 0 && !exists('s:std_in') && exists(':NERDTree') | NERDTree | endif
augroup END
nnoremap <silent> <C-n> :NERDTreeToggle<CR>

" VimCompletesMe
augroup VcmConfig
  autocmd!
  autocmd FileType vim let b:vcm_tab_complete = 'vim'
augroup END

" ALE
let g:ale_sign_column_always = 1
let g:ale_lint_on_text_change = 'normal'

" ------------------------------------------------------------------------------
" Editor settings
" ------------------------------------------------------------------------------
set number
set relativenumber
set laststatus=2
set autoindent
set smartindent
set tabstop=4
set shiftwidth=4
set cursorline
set scrolloff=5
set timeoutlen=1000
set ttimeoutlen=10
set ignorecase
set smartcase
set incsearch
set hlsearch

" Cross-platform system clipboard (macOS: unnamed, Linux X11/Wayland: unnamedplus)
if has('unnamedplus')
  set clipboard=unnamed,unnamedplus
elseif has('clipboard')
  set clipboard=unnamed
endif

" ------------------------------------------------------------------------------
" Appearance & colorscheme
" ------------------------------------------------------------------------------
syntax enable
set background=dark

if has('termguicolors') && $COLORTERM =~# '^\(truecolor\|24bit\)$'
  set termguicolors
endif

augroup CustomHighlights
  autocmd!
  autocmd ColorScheme * highlight CursorLine cterm=NONE ctermbg=234 ctermfg=NONE
  autocmd ColorScheme * highlight Comment cterm=italic
augroup END

try
  colorscheme solarized8
catch /^Vim\%((\a\+)\)\=:E185/
  " Colorscheme not installed yet; keep default until :PlugInstall completes
  highlight CursorLine cterm=NONE ctermbg=234 ctermfg=NONE
  highlight Comment cterm=italic
endtry

" ------------------------------------------------------------------------------
" Local machine overrides (untracked)
" ------------------------------------------------------------------------------
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
