" Portable vimrc: drop it in ~/.vimrc on any box and get a sane setup.
" No plugins needed. Works with:
"   - vim-tiny (Debian/Ubuntu `vi`): just the basic options below
"   - Vim 7.3 and up: everything, with newer features enabled when present
"   - Neovim (any version; 0.11+ also gets LSP/treesitter if servers exist)

" ---------------------------------------------------------------------------
" Basics: no +eval needed, so even vim-tiny reads these
" ---------------------------------------------------------------------------
set nocompatible
silent! set encoding=utf-8
silent! set fileformat=unix
silent! set backspace=indent,eol,start
silent! set tabstop=4 softtabstop=0 expandtab shiftwidth=4 smarttab
silent! set autoindent nosmartindent
silent! set nowrap
silent! set number
silent! set ignorecase smartcase
silent! set hlsearch incsearch showmatch
silent! set scrolloff=10 sidescrolloff=5
silent! set splitbelow splitright
silent! set ttimeout ttimeoutlen=50 updatetime=100
silent! set hidden autoread showcmd ruler laststatus=2 wildmenu
silent! set display=lastline history=1000 nrformats-=octal

" Everything below needs +eval (vim-tiny skips the whole block)
if 1

scriptencoding utf-8

" ---------------------------------------------------------------------------
" Syntax/filetype and version-dependent options
" ---------------------------------------------------------------------------
if has('syntax') && !exists('g:syntax_on')
  syntax enable
endif
if has('autocmd')
  filetype plugin indent on
endif

if exists('+relativenumber')
  set relativenumber
endif
if exists('+colorcolumn')
  set colorcolumn=80
endif
if exists('+signcolumn')
  set signcolumn=yes
endif
if exists('+belloff')
  set belloff=all
else
  set noerrorbells visualbell t_vb=
endif
if exists('+inccommand')
  set inccommand=nosplit
endif
if v:version > 703 || (v:version == 703 && has('patch541'))
  set formatoptions+=j
endif
if has('mouse')
  set mouse=nv
endif
set history=10000

" spelling
set spelllang=en
set spellfile=$HOME/.config/spell-file-jake-en.utf-8.add

" completion: noselect only where <CR> can tell whether anything is selected
set completeopt=menu,menuone
if exists('*complete_info')
  set completeopt+=noselect
endif
if v:version > 704 || (v:version == 704 && has('patch314'))
  set shortmess+=c
endif

" folding: everything open by default
if has('folding')
  set foldmethod=indent foldlevel=99
endif

" cursor shape: block in normal, bar in insert, underline in replace
if !has('nvim') && &term !=# 'linux'
  let &t_SI = "\e[6 q"
  let &t_EI = "\e[2 q"
  if v:version >= 800
    let &t_SR = "\e[4 q"
  endif
endif

" ---------------------------------------------------------------------------
" Colors: 24-bit only where the terminal says it supports it (old Vim and
" Neovim < 0.10 would otherwise garble colors over SSH)
" ---------------------------------------------------------------------------
if has('termguicolors') && !has('nvim-0.10') && $COLORTERM =~# 'truecolor\|24bit'
  if !has('nvim') && $TERM =~# '^\(screen\|tmux\)'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif

set background=dark
silent! colorscheme desert
silent! colorscheme habamax
highlight ColorColumn guibg=#232d38 ctermbg=236

" ---------------------------------------------------------------------------
" Built-in packages: matchit, editorconfig (9.0+), commenting (9.1+)
" ---------------------------------------------------------------------------
if exists(':packadd')
  silent! packadd! matchit
  if !has('nvim')
    silent! packadd! editorconfig
    silent! packadd! comment
  endif
elseif !exists('g:loaded_matchit')
  silent! runtime macros/matchit.vim
endif

" file explorer: tree view, no banner, dotfiles hidden
let g:netrw_liststyle = 3
let g:netrw_banner = 0
let g:netrw_winsize = 30
let g:netrw_list_hide = '\(^\|\s\s\)\zs\.\S\+'

" ---------------------------------------------------------------------------
" Keymaps
" ---------------------------------------------------------------------------
let mapleader = " "

" hide search
nmap <C-n> :noh<CR>

" always search forward with n
nnoremap <expr> n (v:searchforward ? 'n' : 'N')
nnoremap <expr> N (v:searchforward ? 'N' : 'n')

" yank to end
nmap Y y$

" quick file switching (fuzzy <Tab> completion, see :Files below)
nmap <C-p> :Files<Space>
nmap <C-g> :GFiles<Space>

" quick comment
nmap <C-_> gcc
vmap <C-_> gc
if has('nvim')
  nmap <C-/> gcc
  vmap <C-/> gc
endif

" python
nmap <leader>pr :PyRun<CR>
nmap <leader>pi :PyRunI<CR>
nmap <leader>pt :PyRunT<CR>
nmap <leader>py :PyREPL<CR>

" rust
nmap <leader>cb :Cargo build<CR>
nmap <leader>cB :Cargo build --release<CR>
nmap <leader>cc :Cargo check<CR>
nmap <leader>cC :Cargo clippy<CR>
nmap <leader>cr :Cargo run<CR>
nmap <leader>cR :Cargo run --release<CR>
nmap <leader>ct :Cargo test<CR>
nmap <leader>cT :Cargo test --release<CR>
nmap <leader>cwc :Cargo watch -c<CR>
nmap <leader>cwC :Cargo watch -c -x clippy<CR>
nmap <leader>cwr :Cargo watch -c -x run<CR>
nmap <leader>cwR :Cargo watch -c -x "run --release"<CR>
nmap <leader>cwT :Cargo watch -c -x "test --release"<CR>

" LaTeX
nmap <leader>lc :Tex<CR>

" file tree
nnoremap <leader>t :Lexplore<CR>

" ---------------------------------------------------------------------------
" Completion: super-tab, <CR> accepts
" ---------------------------------------------------------------------------
function! JakeHasWordsBefore() abort
  let col = col('.') - 1
  return col > 0 && getline('.')[col - 1] !~# '\s'
endfunction

function! JakeAccept() abort
  if exists('*complete_info') && complete_info(['selected']).selected == -1
    return "\<C-n>\<C-y>"
  endif
  return "\<C-y>"
endfunction

inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : JakeHasWordsBefore() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR> pumvisible() ? JakeAccept() : "\<CR>"
inoremap <C-Space> <C-x><C-o>
inoremap <C-@> <C-x><C-o>

" ---------------------------------------------------------------------------
" Helpers that paper over older Vims
" ---------------------------------------------------------------------------
function! JakeSystemList(cmd, ...) abort
  if a:0
    let out = system(a:cmd, join(a:1, "\n") . "\n")
  else
    let out = system(a:cmd)
  endif
  if empty(out)
    return []
  endif
  return split(substitute(out, '\n$', '', ''), "\n", 1)
endfunction

function! JakeTrim(s) abort
  return substitute(a:s, '^\s*\(.\{-}\)\s*$', '\1', '')
endfunction

" ---------------------------------------------------------------------------
" Fuzzy file finding without fzf: :Files / :GFiles, then <Tab>
" ---------------------------------------------------------------------------
function! JakeFuzzy(list, lead) abort
  if empty(a:lead)
    return a:list
  endif
  if exists('*matchfuzzy')
    return matchfuzzy(a:list, a:lead)
  endif
  " subsequence match: 'mnrs' matches 'src/main.rs'
  let pat = '\V' . join(map(split(a:lead, '\zs'), 'escape(v:val, "\\")'), '\.\*')
  return filter(copy(a:list), 'v:val =~? pat')
endfunction

function! JakeFilesComplete(lead, ...) abort
  if executable('rg')
    let files = JakeSystemList('rg --files')
  elseif executable('fd')
    let files = JakeSystemList('fd --type f')
  else
    let files = filter(split(glob('**'), "\n"), '!isdirectory(v:val)')
  endif
  return JakeFuzzy(files, a:lead)
endfunction

function! JakeGitFilesComplete(lead, ...) abort
  let files = JakeSystemList('git ls-files --cached --others --exclude-standard 2>/dev/null')
  return JakeFuzzy(v:shell_error ? [] : files, a:lead)
endfunction

command! -nargs=1 -complete=customlist,JakeFilesComplete Files edit <args>
command! -nargs=1 -complete=customlist,JakeGitFilesComplete GFiles edit <args>

" ---------------------------------------------------------------------------
" Commenting (gc/gcc) for editors without a built-in one: Vim < 9.1, Nvim < 0.10
" ---------------------------------------------------------------------------
if has('nvim') ? !has('nvim-0.10') : !has('patch-9.1.0375')
  function! JakeToggleComment(first, last) abort
    let cms = empty(&commentstring) ? '# %s' : &commentstring
    let parts = split(substitute(cms, '%s', "\n", ''), "\n", 1) + ['']
    let l = JakeTrim(parts[0])
    let r = JakeTrim(parts[1])
    let lines = filter(getline(a:first, a:last), 'v:val =~# "\\S"')
    let uncomment = len(filter(copy(lines), 'stridx(JakeTrim(v:val), l) != 0')) == 0
    for lnum in range(a:first, a:last)
      let line = getline(lnum)
      if line !~# '\S'
        continue
      endif
      if uncomment
        let line = substitute(line, '^\(\s*\)\V' . escape(l, '\') . '\m \?', '\1', '')
        if !empty(r)
          let line = substitute(line, ' \?\V' . escape(r, '\') . '\m\s*$', '', '')
        endif
      else
        let indent = matchstr(line, '^\s*')
        let line = indent . l . ' ' . strpart(line, len(indent)) . (empty(r) ? '' : ' ' . r)
      endif
      call setline(lnum, line)
    endfor
  endfunction
  function! JakeCommentOp(type) abort
    call JakeToggleComment(line("'["), line("']"))
  endfunction
  nnoremap <silent> gc :set operatorfunc=JakeCommentOp<CR>g@
  nnoremap <silent> gcc :<C-u>call JakeToggleComment(line('.'), line('.') + v:count1 - 1)<CR>
  xnoremap <silent> gc :<C-u>call JakeToggleComment(line("'<"), line("'>"))<CR>
endif

" ---------------------------------------------------------------------------
" Format on save, only when the formatter is installed
" ---------------------------------------------------------------------------
let g:rustfmt_autosave = 1

function! JakeFormatWith(cmd) abort
  if !executable(split(a:cmd)[0])
    return
  endif
  let view = winsaveview()
  let input = getline(1, '$')
  let output = JakeSystemList(a:cmd, input)
  if v:shell_error == 0 && output !=# input && !empty(output)
    silent! undojoin
    silent keepjumps call setline(1, output)
    if line('$') > len(output)
      silent keepjumps execute (len(output) + 1) . ',$delete _'
    endif
  endif
  call winrestview(view)
endfunction

let g:jake_prettier = 'prettier --print-width 80 --tab-width 2 --no-use-tabs'
      \ . ' --prose-wrap preserve --html-whitespace-sensitivity css --stdin-filepath '

" ---------------------------------------------------------------------------
" Commands
" ---------------------------------------------------------------------------
command! Tex !latexmk -pdf %
command! TexOpen execute 'silent !open -a Skim ' . shellescape(expand('%:p:r') . '.pdf', 1)
command! Sleek !sleek %
" the rust ftplugin's buffer-local :Cargo (Vim 8.2+/Neovim) takes precedence
command! -nargs=+ Cargo !cargo <args>

function! JakeTerm(cmd) abort
  let height = winheight(0) / 4
  if has('nvim')
    execute height . 'split'
    execute 'terminal ' . a:cmd
    startinsert
  elseif has('terminal')
    execute 'botright terminal ++rows=' . height . ' ' . a:cmd
  else
    execute '!' . a:cmd
  endif
endfunction

command! PyRun call JakeTerm('python3 ' . shellescape(expand('%')))
command! PyRunI call JakeTerm('python3 -i ' . shellescape(expand('%')))
command! PyRunT call JakeTerm('pytest ' . shellescape(expand('%')))
command! PyREPL call JakeTerm('python3')

" ---------------------------------------------------------------------------
" Autocommands
" ---------------------------------------------------------------------------
if has('autocmd')
  augroup jake
    autocmd!
    autocmd FileType c,cpp,h setlocal colorcolumn=90
    autocmd FileType javascript,javascriptreact,typescript,typescriptreact
          \ setlocal tabstop=2 softtabstop=0 expandtab shiftwidth=2 smarttab
    autocmd FileType python setlocal colorcolumn=90
    autocmd FileType rust setlocal colorcolumn=99
    autocmd FileType sql setlocal tabstop=2 softtabstop=0 expandtab shiftwidth=2 smarttab
    autocmd FileType text,gitcommit,markdown,rst setlocal textwidth=80 wrap linebreak nolist spell
          \ tabstop=2 softtabstop=0 expandtab shiftwidth=2 smarttab
    autocmd FileType tex setlocal textwidth=90 colorcolumn=90 spell
    if executable('latexmk')
      autocmd BufWritePost *.tex silent Tex
    endif

    autocmd BufWritePre *.c,*.cpp,*.h,*.hpp,*.cc,*.cxx
          \ call JakeFormatWith('clang-format --assume-filename=' . shellescape(expand('%:p')))
    autocmd BufWritePre *.js,*.jsx,*.mjs,*.cjs,*.ts,*.tsx,*.css,*.less,*.scss,*.json,*.graphql,*.vue,*.html
          \ call JakeFormatWith(g:jake_prettier . shellescape(expand('%:p')))
  augroup END
endif

" ---------------------------------------------------------------------------
" Neovim 0.11+: LSP, diagnostics, completion and treesitter, all built in.
" The Lua is kept as a list of strings so older Vims (and vim-tiny, which
" counts any line starting with `if`/`end`) never try to parse it.
" ---------------------------------------------------------------------------
if has('nvim-0.11')
  execute 'lua' join([
        \ '-- diagnostics + sign icons',
        \ 'vim.diagnostic.config({',
        \ '  signs = {',
        \ '    text = {',
        \ '      [vim.diagnostic.severity.ERROR] = "● ",',
        \ '      [vim.diagnostic.severity.WARN] = "⚠ ",',
        \ '      [vim.diagnostic.severity.HINT] = "\239\160\181 ", -- nerd font U+F835',
        \ '      [vim.diagnostic.severity.INFO] = "\239\132\169 ", -- nerd font U+F129',
        \ '    },',
        \ '  },',
        \ '  update_in_insert = true,',
        \ '})',
        \ '',
        \ 'local function jump(count)',
        \ '  return function()',
        \ '    vim.diagnostic.jump({',
        \ '      count = count,',
        \ '      on_jump = function(_, bufnr)',
        \ '        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })',
        \ '      end,',
        \ '    })',
        \ '  end',
        \ 'end',
        \ '',
        \ 'local function map(lhs, rhs)',
        \ '  vim.keymap.set("n", lhs, rhs, { silent = true })',
        \ 'end',
        \ 'map("<space>e", vim.diagnostic.open_float)',
        \ 'map("[d", jump(-1))',
        \ 'map("]d", jump(1))',
        \ 'map("<space>q", vim.diagnostic.setloclist)',
        \ 'map("gD", vim.lsp.buf.declaration)',
        \ 'map("gd", vim.lsp.buf.definition)',
        \ 'map("K", vim.lsp.buf.hover)',
        \ 'map("gi", vim.lsp.buf.implementation)',
        \ 'map("<C-k>", vim.lsp.buf.signature_help)',
        \ 'map("<space>D", vim.lsp.buf.type_definition)',
        \ 'map("<space>rn", vim.lsp.buf.rename)',
        \ 'map("<space>ca", vim.lsp.buf.code_action)',
        \ 'map("gr", vim.lsp.buf.references)',
        \ 'map("<space>f", vim.lsp.buf.format)',
        \ '',
        \ '-- language servers (no nvim-lspconfig needed); only enabled if installed',
        \ 'local servers = {',
        \ '  clangd = {',
        \ '    cmd = { "clangd" },',
        \ '    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },',
        \ '    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },',
        \ '  },',
        \ '  pylsp = {',
        \ '    cmd = { "pylsp" },',
        \ '    filetypes = { "python" },',
        \ '    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },',
        \ '  },',
        \ '  rust_analyzer = {',
        \ '    cmd = { "rust-analyzer" },',
        \ '    filetypes = { "rust" },',
        \ '    root_markers = { "Cargo.toml", ".git" },',
        \ '  },',
        \ '  ts_ls = {',
        \ '    cmd = { "typescript-language-server", "--stdio" },',
        \ '    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },',
        \ '    root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },',
        \ '  },',
        \ '}',
        \ 'for name, config in pairs(servers) do',
        \ '  if vim.fn.executable(config.cmd[1]) == 1 then',
        \ '    vim.lsp.config(name, config)',
        \ '    vim.lsp.enable(name)',
        \ '  end',
        \ 'end',
        \ '',
        \ '-- LSP completion popup as you type',
        \ 'vim.api.nvim_create_autocmd("LspAttach", {',
        \ '  group = vim.api.nvim_create_augroup("jake_vimrc_lsp", { clear = true }),',
        \ '  callback = function(args)',
        \ '    local client = vim.lsp.get_client_by_id(args.data.client_id)',
        \ '    if client and client:supports_method("textDocument/completion") then',
        \ '      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })',
        \ '    end',
        \ '  end,',
        \ '})',
        \ '',
        \ '-- treesitter highlighting + folds for any filetype with an installed parser',
        \ 'vim.api.nvim_create_autocmd("FileType", {',
        \ '  group = vim.api.nvim_create_augroup("jake_vimrc_ts", { clear = true }),',
        \ '  callback = function(args)',
        \ '    if pcall(vim.treesitter.start, args.buf) then',
        \ '      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"',
        \ '      vim.wo[0][0].foldmethod = "expr"',
        \ '      vim.wo[0][0].foldlevel = 99',
        \ '    end',
        \ '  end,',
        \ '})',
        \ ], "\n")
endif

endif
