# vimrc

A single-file, plugin-free vimrc for servers and other boxes where only the
distro's Vim is available. It mirrors my Neovim setup's keymaps, options and
filetype settings using only what ships with the editor.

## Install

```sh
curl -fsSL jakeledoux.com/vimrc -o ~/.vimrc
```

or, without curl:

```sh
wget -qO ~/.vimrc jakeledoux.com/vimrc
```

The same file is also at
`https://raw.githubusercontent.com/jakeledoux/vimrc/main/vimrc`.

To use it with Neovim on a box that has no Neovim config of its own:

```sh
mkdir -p ~/.config/nvim && echo 'source ~/.vimrc' > ~/.config/nvim/init.vim
```

## What works where

| | vim-tiny (`vi`) | Vim 7.3+ | Vim 9.1+ | Neovim 0.11+ |
|---|---|---|---|---|
| Indent, search, numbers, splits, scroll margins | ✓ | ✓ | ✓ | ✓ |
| Relative numbers, color column, sign column, syntax, colors | | ✓ | ✓ | ✓ |
| All leader keymaps, `n`/`N`, `Y`, `<C-n>` | | ✓ | ✓ | ✓ |
| Commenting (`gc`, `gcc`, `Ctrl-/`) | | ✓ (fallback) | ✓ (built in) | ✓ (built in) |
| `:Files` / `:GFiles` fuzzy `<Tab>` completion (`<C-p>` / `<C-g>`) | | ✓ | ✓ | ✓ |
| Super-tab completion, `<CR>` accepts | | ✓ | ✓ | ✓ |
| Format on save (rustfmt, clang-format, prettier, if installed) | | ✓ | ✓ | ✓ |
| `:PyRun` etc. in a terminal split | | `!` fallback before 8.1 | ✓ | ✓ |
| `.editorconfig` | | | ✓ (9.0+) | ✓ |
| LSP (clangd, pylsp, rust-analyzer, ts_ls if installed), diagnostics, treesitter | | | | ✓ |

Newer features switch on automatically when the editor supports them; older
editors just skip them.

Colors use `habamax` (Vim 9 / Neovim 0.8+) and fall back to `desert`. 24-bit
color is only turned on when `$COLORTERM` says the terminal supports it.
