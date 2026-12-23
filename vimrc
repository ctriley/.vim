" vundle required
set nocompatible
filetype off

set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin()

Plugin 'VundleVim/Vundle.vim'
Plugin 'gmarik/vundle'
Plugin 'altercation/vim-colors-solarized'
Plugin 'bfrg/vim-cpp-modern'

call vundle#end()

filetype plugin indent on  " required!
syntax enable

if has('unix')
    if has('mac')
    else
        set t_Co=16
        let g:solarized_termcolor=16
    endif
endif

" Sets how many lines of history VIM has to remember
set history=500

" Enable filetype plugins
filetype plugin on
filetype indent on

" Set to auto read when a file is changed from the outside
set autoread

" Set 7 lines to the cursor - when moving vertically using j/k
set so=7

" Load the English menus once, before Solarized adds its own menu.
if has('vim_starting')
    let $LANG='en'
    set langmenu=en
    source $VIMRUNTIME/delmenu.vim
    source $VIMRUNTIME/menu.vim
endif

" Vim uses the terminal's OSC 11 replies to update 'background' and reload
" Solarized. Setting 'background' explicitly disables this detection.
if !empty($TMUX) && has('termresponse') && empty(&t_RB)
    let &t_RB = "\e]11;?\x07"
endif

if has('gui_running')
    set background=light
elseif !has('ttyin') || !has('ttyout') || !has('termresponse') || empty(&t_RB)
    set background=dark
elseif has('timers') && exists('*echoraw') && exists('v:termrbgresp')
    function! s:RefreshBackground(...) abort
        if mode() !=# 't' && get(g:, 'colors_name', '') ==# 'solarized'
            call echoraw(&t_RB)
        endif
    endfunction

    function! s:WatchBackground(timer) abort
        " Keep dark mode on terminals that ignore Vim's startup query.
        if empty(v:termrbgresp)
            set background=dark
            return
        endif
        let s:bg_timer = timer_start(15000, function('s:RefreshBackground'), {'repeat': -1})
        augroup solarized_background
            autocmd!
            autocmd FocusGained,VimResume * call s:RefreshBackground()
        augroup END
    endfunction

    if exists('s:bg_timer')
        call timer_stop(s:bg_timer)
    endif
    let s:bg_timer = timer_start(2000, function('s:WatchBackground'))
endif
colorscheme solarized

" Turn on the Wild menu
set wildmenu

" Ignore compiled files
set wildignore=*.o,*~,*.pyc
if has("win16") || has("win32")
    set wildignore+=.git\*,.hg\*,.svn\*
else
    set wildignore+=*/.git/*,*/.hg/*,*/.svn/*,*/.DS_Store
endif

"Always show current position
set ruler

" Height of the command bar
set cmdheight=2

" A buffer becomes hidden when it is abandoned
set hid

" Configure backspace so it acts as it should act
set backspace=eol,start,indent
set whichwrap+=<,>,h,l

" Ignore case when searching
set ignorecase

" When searching try to be smart about cases 
set smartcase

" Highlight search results
set hlsearch

" Makes search act like search in modern browsers
set incsearch 

" Don't redraw while executing macros (good performance config)
set lazyredraw 

" For regular expressions turn magic on
set magic

" Show matching brackets when text indicator is over them
set showmatch 
" How many tenths of a second to blink when matching brackets
set mat=2

" No annoying sound on errors
set noerrorbells
set novisualbell
set t_vb=
set tm=500

" Properly disable sound on errors on MacVim
if has("gui_macvim")
    autocmd GUIEnter * set vb t_vb=
endif

" Turn backup off, since most stuff is in SVN, git et.c anyway...
set nobackup
set nowb
set noswapfile


" Use spaces instead of tabs
set expandtab

" Be smart when using tabs ;)
set smarttab

" 1 tab == 4 spaces
set shiftwidth=4
set tabstop=4

" Linebreak on 500 characters
set lbr
set tw=500

set ai "Auto indent
set si "Smart indent
set wrap "Wrap lines

" Always show the status line
set laststatus=2


" stuff Connor added
if has('gui_running')
    highlight ColorColumn guibg=lightgrey
endif
set colorcolumn=80
set relativenumber

augroup yaml_fix
    autocmd!
    autocmd FileType yaml setlocal ts=2 sts=2 sw=2 expandtab indentkeys-=0# indentkeys-=<:>
augroup END

autocmd FileType javascript set sw=2
autocmd FileType javascript set ts=2
autocmd FileType javascript set sts=2
autocmd FileType javascript set textwidth=79
