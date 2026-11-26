# Deferred: startup-only housekeeping. Forks brew, git, and fnm-prune when due.
() {
  # Install zellij on a machine that doesn't have it yet.
  if ! command -v zellij >/dev/null; then
    print 'zellij is not installed. Installing…'
    brew install zellij
  fi

  # Prune fnm's stale multishell links (it never does), at most daily, detached:
  # a sweep of a large backlog takes ~1s. `(Nmh-24)` matches only if the stamp was
  # touched within 24h, so the common case costs no forks. Must stay above the
  # early return below.
  local fnm_stamp=/tmp/.fnm-prune-last-run
  local -a fnm_fresh=( $fnm_stamp(Nmh-24) )
  if (( ! $#fnm_fresh )); then
    touch "$fnm_stamp"
    ( fnm-prune -q ) &!
  fi

  # Auto-update ~/.config (and ~/.config/work, if present) from origin/main,
  # at most hourly, in the background.
  local stamp=/tmp/.config-last-check interval=3600
  if [[ -f $stamp ]]; then
    local last=$(stat -f %m "$stamp" 2>/dev/null || echo 0) now=$(date +%s)
    (( now - last < interval )) && return
  fi
  (
    touch "$stamp"
    local repo
    for repo in ~/.config ~/.config/work; do
      [[ -d $repo/.git ]] || continue
      git -C $repo fetch --quiet origin main 2>/dev/null || continue
      [[ "$(git -C $repo rev-parse HEAD)" == "$(git -C $repo rev-parse origin/main)" ]] && continue
      git -C $repo pull --ff-only origin main --quiet && print "${repo/#$HOME/~} updated from origin/main"
    done
  ) &!
}
