# Deferred: needs Zim modules loaded (widgets, completion, lazyload).
() {
  # history-substring-search: bind up/down (widgets exist only after the module).
  zmodload -F zsh/terminfo +p:terminfo
  local key
  for key ('^[[A' '^P' ${terminfo[kcuu1]}) bindkey ${key} history-substring-search-up
  for key ('^[[B' '^N' ${terminfo[kcud1]}) bindkey ${key} history-substring-search-down

  # fzf-tab / completion styling. Set after Zim's completion module so ours win.
  zstyle ':completion:*:git-checkout:*' sort false
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
  zstyle ':completion:*' menu no
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
  zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
  zstyle ':fzf-tab:*' use-fzf-default-opts yes
  zstyle ':fzf-tab:*' switch-group '<' '>'

  # magic-enter: bare Enter runs git status (in a repo) or a dir listing.
  zstyle ':zshzoo:magic-enter' command 'ls -lha .'
  zstyle ':zshzoo:magic-enter' git-command 'g status -u .'

  # Lazy pyenv (`lazyload` comes from the qoomon/zsh-lazyload Zim module):
  # `pyenv init` runs only on first actual use.
  command -v lazyload >/dev/null && lazyload pyenv -- 'eval "$(pyenv init -)"'

  # bun completions, if bun is installed.
  [[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
}
