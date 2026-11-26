# zsh startup: where new shell code goes

Read this file before you add or move zsh code in `~/.config/zshrc` or `~/.config/work/zshrc`.

## Two phases

- **Eager**: the code runs before the first prompt. Every millisecond here delays the prompt.
- **Deferred**: `zsh-defer` runs the code after the first prompt, when the line editor is idle.

Agent shells (for example the Claude Code Bash tool) source `.zshrc`, but they never reach the deferred phase. `zsh -c` never reaches it either. Anything that an agent shell needs (`PATH`, environment variables) must be eager.

## Decide the phase

Put the code in a `deferred/` folder if one or more of these conditions is true:

1. It calls `compdef` or `compinit`, or it sources a completion script.
2. It needs a Zim module: a `zstyle` for fzf-tab or magic-enter, a `bindkey` to a module widget, or `lazyload`.
3. It forks a process on every shell start: `$(cmd)`, `eval "$(tool init)"`, or `source <(cmd)`. Note: `$(<file)` does not fork in zsh.
4. It sources a file that takes more than 1 ms. Measure it (see "Check your change").
5. It uses the network.

Otherwise, make it eager. Eager code includes `export`, `PATH` changes, `alias`, `setopt`, and function definitions.

If a tool's output must be eager, cache the output in a file. Rebuild the cache only when the tool binary changes. Example: the starship cache in `.zshrc`.

## Where each kind of code goes

| Kind of code | Personal (`~/.config`, pushed to github.com) | Work (`~/.config/work`, GHE) |
|---|---|---|
| Alias | `zshrc/aliases.zsh` (`mkalias NAME`) | `work/zshrc/aliases.zsh` (`mkalias -w NAME`) |
| Function | `zshrc/functions/NAME`, one function per file | `work/zshrc/functions/NAME` |
| Other eager code | `zshrc/NAME.zsh` | `work/zshrc/NAME.zsh` |
| Deferred code | `zshrc/deferred/NAME.zsh` | `work/zshrc/deferred/NAME.zsh` |
| Tokens and passwords | `zshrc/.IGNORE_NAME` (gitignored) | `work/secrets.zsh` (gitignored) |

Work content goes only in `~/.config/work`. Work content includes company hostnames, internal tools, internal paths, and tokens. The personal repo is pushed to a personal github.com account.

Each new `*.zsh` file loads automatically. Do not add a `source` line to `.zshrc`.

## Load order

A later file wins when two files define the same name.

Eager:

1. Inline code in `.zshrc`, then `zshrc/git_aliases`
2. `zshrc/*.zsh`
3. `work/secrets.zsh`
4. `work/zshrc/*.zsh`
5. `zshrc/.IGNORE_*`
6. `functions/` folders (autoloaded: each function loads on its first call)

Deferred (each file is one `zsh-defer` task):

1. Zim (`~/.zim/init.zsh`), which runs `compinit`
2. `zshrc/deferred/*.zsh`
3. `work/zshrc/deferred/*.zsh`

Files in one folder load in name order. Add a number prefix (`10-name.zsh`) only when the order matters.

## Rules for deferred files

- `zsh-defer` sources each file inside a function. `local` and plain `typeset` create function-local variables. Use `typeset -g` for a global variable.
- Wrap temporary variables in an anonymous function: `() { local x; ... }`.
- Start each file with a one-line comment that names the condition from "Decide the phase". Example: `# Deferred: needs compinit (Zim).`

## Rules for eager files

- Do not fork. Use zsh parameter expansion, glob qualifiers, and builtins.
- Start the file with a comment that says it is eager.

## Check your change

1. Check the syntax: `zsh -n FILE`.
2. Measure the eager phase: `hyperfine -w 3 'zsh -i -c exit'`. Compare the result with a run before your change. The deferred phase does not run in this command.
3. Profile the eager phase: `ZSH_PROFILE_STARTUP=1 zsh -i -c exit`.
4. Check deferred code in a new terminal tab. Wait one second, then use the feature.
