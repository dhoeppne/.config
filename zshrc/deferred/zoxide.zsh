# Deferred: forks `zoxide init` on every shell start.
# Frecency-based `cd`. `--cmd cd` enhances `cd` itself (normal `cd path` still
# works; frecency kicks in otherwise, `cdi` opens an fzf picker) so the `z`
# alias stays pointed at zellij.
eval "$(zoxide init zsh --cmd cd)"
