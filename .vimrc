" Note to self re configuring (N)VIM:
"
" VIM uses:
"     ~/.vimrc     (configuration)
"     ~/.viminfo   ("shared data": history, registers, marks, etc.)
"     ~/.vim/      (everything else)
"
"       for example:
"           ~/.vim/plugin/   (plugins)
"           ~/.vim/ftplugin/ (filetype scripts)
"           ~/.vim/indent/   (indent scripts)
"           ~/.vim/syntax/   (syntax highlighting scripts)
"           ~/.vim/colors/   (color schemes)
"
" NVIM is XDG-compliant. XDG specifies:
"   XDG_CONFIG_HOME (default ~/.config/):      user-specific config files
"   XDG_DATA_HOME   (default ~/.local/share/): user-specific data files
"   XDG_STATE_HOME  (default ~/.local/state/): user-specific state files
"   XDG_CACHE_DIR   (default ~/.cache/):       user-specific cache files
"
"  "State", as opposed to "data", is for less important / non-portable data.
"
" So NVIM uses:
"     ~/.config/nvim/       (configuration, notably `init.vim`)
"     ~/.local/state/nvim/  (logs, undo, swap files, shared data)
"     ~/.local/share/nvim/  (nothing?)
"     ~/.cache/nvim/        (nothing?)
"
" For full documentation, see `:help starting` in (n)vim.



" I don't need support for Python-based plugins, and Neovim starts up
" much quicker without having to search for the right Python3 executable.
let g:loaded_python3_provider = 0
" Ditto for the other supported non-Lua languages.
let g:loaded_perl_provider = 0
let g:loaded_ruby_provider = 0
let g:loaded_node_provider = 0


set encoding=utf-8          " set encoding to utf-8
set number                  " display numbers
set tabstop=4               " number of spaces in a tab
set shiftwidth=4            " >> shifts by 4 spaces, i.e. one tab
set expandtab               " use spaces instead of tabs
set nojoinspaces
set nowrap

" enables the mouse
set mouse=a

set splitbelow   " open horizontal splits below by default
set splitright   " open vertical splits on the right by default

" this makes pane resizing work in tmux:
if !has("nvim")
    if has("mouse_sgr")
        set ttymouse=sgr
    else
        set ttymouse=xterm2
    endif
endif

"filetype on         " automatically detect filetype
"filetype plugin on  " activate appropriate plugin for the filetype
"filetype indent on  " indent code
"
" or in a single command:
"
filetype plugin indent on
syntax on

" To automatically set tabs (et/ts/sw/sts) in Javascript/Haskell/YAML files:
autocmd filetype javascript setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2
autocmd filetype haskell setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2
autocmd filetype yaml setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2
" Interpret files whose name starts with "Jenkinsfile" as Groovy scripts
autocmd BufNewFile,BufRead Jenkinsfile* setfiletype groovy

if has("nvim")
    colorscheme vim
else
    colorscheme default
endif
set background=light

" for visualising whitespace:
set listchars=eol:¬,tab:>·,precedes:<,space:␣
"set list

" for horizontal scrolling
map <C-L> 10zl  " rightward
map <C-H> 10zh  " leftward

" for highlighting search results
" (turn off once with :noh)
set hlsearch
set ruler

" Have certain common commands use LSP when available.
if has('nvim')
    lua << EOF
    vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
            local opts = { buffer = args.buf }
            -- "n" is for normal mode
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts) -- "Go to definition"
            vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts) -- "Go to declaration"
            vim.keymap.set("n", "gr", vim.lsp.buf.references, opts) -- "Find references"
            vim.keymap.set("n", "K", vim.lsp.buf.hover, opts) -- "Hover"
            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts) -- "Rename symbol"
            vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- "Code action"
        end
    })
EOF
endif

" I usually set either both or none.
command! -nargs=0 Wrap setlocal wrap linebreak
command! -nargs=0 Nowrap setlocal nowrap nolinebreak
