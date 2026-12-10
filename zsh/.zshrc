# zmodload zsh/zprof

for prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  if [[ -x "$prefix/bin/brew" ]]; then
    export HOMEBREW_PREFIX="$prefix"
    export PATH="$prefix/bin:$prefix/sbin:$PATH"
    break
  fi
done
unset prefix

eval "$(starship init zsh)"

autoload -Uz compinit
# if .zcompdump is missing or older than 24h, rebuild; otherwise use cache.
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# Loaded after compinit so that it can register completions with compdef.
[ -f "${ZDOTDIR:-$HOME}/.zsh/local.zsh" ] && source "${ZDOTDIR:-$HOME}/.zsh/local.zsh"

source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#fff,bg=cyan,bold,underline"

export NVM_DIR="$HOME/.nvm"

_lazynvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
}

for cmd in nvm node npm npx; do
  eval "${cmd}() { _lazynvm; ${cmd} \"\$@\" }"
done

export GPG_TTY=$(tty)
export TERM="xterm-256color"
export EDITOR="nvim"
# lazygit reads ~/Library/Application Support on macOS; use one path everywhere.
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.composer/vendor/bin:$PATH"
export PATH="$HOME/src/executables:$PATH"

# zprof

unalias n 2>/dev/null
n() { if (( $# )); then nvim "$@"; else nvim .; fi }
alias l="lazygit"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"


# Added by Antigravity CLI installer
export PATH="/Users/ilcors-dev/.local/bin:$PATH"

. "$HOME/.config/laravel-cli/env.sh"
