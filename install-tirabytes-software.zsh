#!/bin/zsh
# Fresh-Mac setup: every command from https://tirabytes.com/articles/software-i-use
# Run on a newly built macOS:  zsh install-tirabytes-software.zsh
# Safe to re-run: brew skips what's installed, config lines are added once.
#
# The article's macOS apps have download links only (no install commands),
# so install those by hand:
#   Vorssaint      https://vorssaint.com
#   Itsycal        https://www.mowglii.com/itsycal
#   Search Browser https://searchbrowser.app
#   Raycast        https://www.raycast.com
#   Ghostty        https://ghostty.org
#   IINA           https://iina.io
set -u

BREW_TOOLS=(fastfetch btop glances tio fping nmap openssl yt-dlp bat rbenv ruby vim zoxide fzf)
RUBY_GEMS=(colorls)

echo "=============================================="
echo " This script will install:"
echo "=============================================="
if command -v brew >/dev/null; then
  echo " Homebrew: already installed ($(command -v brew))"
else
  echo " Homebrew: NOT installed — will be installed first"
fi
echo ""
echo " Homebrew formulae:"
for tool in "${BREW_TOOLS[@]}"; do
  if command -v brew >/dev/null && brew list --formula "$tool" >/dev/null 2>&1; then
    echo "   [already installed] $tool"
  else
    echo "   [will install]      $tool"
  fi
done
echo ""
echo " Ruby gems (installed after Ruby, via gem):"
for gem_name in "${RUBY_GEMS[@]}"; do
  if command -v "$gem_name" >/dev/null; then
    echo "   [already installed] $gem_name"
  else
    echo "   [will install]      $gem_name"
  fi
done
echo ""
echo " Plus shell setup: bat/colorls aliases, Ruby PATH, zoxide + fzf"
echo " hooks in ~/.zshrc, and the vim cheatsheet (F2 panel)."
echo "=============================================="
read "?Press Enter to continue, or Ctrl-C to cancel... "
echo ""

echo "== Homebrew =="
if ! command -v brew >/dev/null; then
  # Article command, verbatim:
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || exit 1
fi
# Make brew usable in this session and future shells (Apple Silicon path;
# harmless if Homebrew's installer already added it).
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  grep -qxF 'eval "$(/opt/homebrew/bin/brew shellenv)"' "$HOME/.zprofile" 2>/dev/null \
    || echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi

echo "== Installing Homebrew tools (already-installed ones are skipped) =="
# Article command, verbatim (colorls excluded there too — it's a Ruby gem):
brew install fastfetch btop glances tio fping nmap openssl yt-dlp bat rbenv ruby vim zoxide fzf || exit 1

ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"
add_line() { grep -qxF "$1" "$ZSHRC" || echo "$1" >> "$ZSHRC"; }

echo "== Shell setup (.zshrc, each line added once) =="
add_line "alias cat='bat'"
add_line 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"'
add_line 'export GEM_HOME="$(brew --prefix)/lib/ruby/gems/$(ruby -e '\''puts RbConfig::CONFIG["ruby_version"]'\'')"'
add_line 'export PATH="$GEM_HOME/bin:$PATH"'
add_line "alias ls='colorls -lA'"
add_line 'eval "$(zoxide init zsh)"'
add_line 'source <(fzf --zsh)'

# Ruby paths for this session, so gem/colorls land in the right place
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
export GEM_HOME="$(brew --prefix)/lib/ruby/gems/$(ruby -e 'puts RbConfig::CONFIG["ruby_version"]')"
export PATH="$GEM_HOME/bin:$PATH"

echo "== colorls (Ruby gem) =="
command -v colorls >/dev/null || gem install colorls

echo "== Vim cheatsheet =="
mkdir -p "$HOME/.vim"
if [[ ! -f "$HOME/.vim/cheatsheet.txt" ]]; then
cat > "$HOME/.vim/cheatsheet.txt" <<'CHEAT'
╭──────────────────────────────╮
│        VIM CHEATSHEET        │
╰──────────────────────────────╯

  MODES
  ─────────────────────────────
  i        insert mode
  Esc      normal mode
  v        visual select
  V        line select
  C-v      block select

  FILE
  ─────────────────────────────
  :w       save
  :q       quit
  :wq      save & quit
  :q!      discard changes

  EDIT
  ─────────────────────────────
  u        undo
  C-r      redo
  yy       copy line
  dd       cut line
  p        paste
  x        delete char
  ciw      change inner word
  diw      delete inner word
  >> / <<  indent / outdent

  NAVIGATE
  ─────────────────────────────
  /word    search
  n / N    next / prev match
  gg / G   top / bottom
  :42      go to line 42

  WINDOWS
  ─────────────────────────────
  C-w w    switch pane
  C-w v    vertical split
  C-w s    horizontal split
  :sp      split open file
  :tabnew  new tab
  gt / gT  next / prev tab
  F2       toggle this panel
CHEAT
fi
if ! grep -q "Cheatsheet panel" "$HOME/.vimrc" 2>/dev/null; then
cat >> "$HOME/.vimrc" <<'VIMRC'

" ── Cheatsheet panel ──────────────────────────────────────────
highlight CheatHeader  ctermfg=141 guifg=#bd93f9 gui=bold
highlight CheatSection ctermfg=117 guifg=#8be9fd gui=bold
highlight CheatKey     ctermfg=228 guifg=#f1fa8c
highlight CheatDesc    ctermfg=250 guifg=#f8f8f2
highlight CheatRule    ctermfg=240 guifg=#6272a4

function! s:CheatSyntax()
  syntax match CheatHeader  /^╭.*╮$\|^│.*│$\|^╰.*╯$/
  syntax match CheatSection /^  [A-Z][A-Z ]*$/
  syntax match CheatRule    /^  ─\+$/
  syntax match CheatKey     /^  \S\+/ containedin=ALLBUT,CheatHeader,CheatSection,CheatRule
  syntax match CheatDesc    /  \S\+  \+\zs.*$/ containedin=ALLBUT,CheatHeader,CheatSection,CheatRule
endfunction

function! ToggleCheatsheet()
  let l:buf = bufnr('cheatsheet.txt')
  if l:buf != -1 && bufwinnr(l:buf) != -1
    execute bufwinnr(l:buf) . 'close'
  else
    let l:file = expand('~/.vim/cheatsheet.txt')
    let l:width = 34
    if filereadable(l:file)
      let l:lines = readfile(l:file)
      let l:max = max(map(copy(l:lines), 'strdisplaywidth(v:val)'))
      let l:width = max([l:max + 2, 34])
    endif
    let l:width = min([l:width, float2nr(&columns * 0.4)])
    botright vnew
    execute 'vertical resize ' . l:width
    setlocal buftype=nofile bufhidden=hide noswapfile nonumber norelativenumber wrap
    if filereadable(l:file)
      execute 'silent read ' . l:file
      1delete _
    endif
    setlocal nomodifiable filetype=cheatsheet
    call s:CheatSyntax()
    wincmd p
  endif
endfunction

nnoremap <F2> :call ToggleCheatsheet()<CR>
autocmd FileType cheatsheet call s:CheatSyntax()
autocmd VimEnter * call ToggleCheatsheet()
VIMRC
fi

echo ""
echo "== Verification =="
for cmd in fastfetch btop glances tio fping nmap yt-dlp bat rbenv ruby vim zoxide fzf colorls; do
  if command -v "$cmd" >/dev/null; then
    printf "%-10s %s\n" "$cmd" "$($cmd --version 2>/dev/null | head -1)"
  else
    printf "%-10s MISSING\n" "$cmd"
  fi
done
printf "%-10s %s\n" "openssl" "$(openssl version 2>/dev/null)"
echo ""
echo "Done. Open a new Ghostty window so the .zshrc changes take effect."
