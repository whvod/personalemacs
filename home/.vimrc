" Restored from github.com/whvod/home_backup (2019), with fixes noted below.

" Keep Vim's built-in defaults (syntax, incsearch, showcmd, scrolloff, return to
" last cursor position...). Vim stops loading these once a ~/.vimrc exists.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

set nocompatible              " be iMproved, required
filetype off                  " required

" set the runtime path to include Vundle and initialize
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin()

" let Vundle manage Vundle, required
Plugin 'VundleVim/Vundle.vim'

" Git commands inside Vim (:Git, :Gdiffsplit, :Git blame ...)
Plugin 'tpope/vim-fugitive'

" Fuzzy file finder. Replaces Command-T, which needs Vim built with Ruby
" (this Vim isn't) and whose current version only runs in Neovim.
" Ctrl-P or <leader>t (Command-T's old key) to open it.
Plugin 'ctrlpvim/ctrlp.vim'

" HTML expansion: type div#main>ul>li*3 then Ctrl-E
Plugin 'rstacruz/sparkup', {'rtp': 'vim/'}

Plugin 'flazz/vim-colorschemes'

call vundle#end()            " required
filetype plugin indent on    " required
"
" Brief help
" :PluginList       - lists configured plugins
" :PluginInstall    - installs plugins; append `!` to update or just :PluginUpdate
" :PluginSearch foo - searches for foo; append `!` to refresh local cache
" :PluginClean      - confirms removal of unused plugins; append `!` to auto-approve removal
"
" see :h vundle for more details or wiki for FAQ
" Put your non-Plugin stuff after this line

" sparkup.py wants `python`; this wrapper runs it with python3 instead.
let g:sparkup = expand('~/.vim/sparkup-py3')

nnoremap <leader>t :CtrlP<CR>

colorscheme Monokai
set number

" No .swp swap files (they ended up committed in git repos).
set noswapfile
