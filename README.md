# dotfiles

Shell, tmux, git, tig and yazi configuration that works on any machine: macOS, Ubuntu boxes and ssh sessions. It holds no secrets, credentials or personal data. Neovim's configuration lives in its own repo, [kickstart.nvim](https://github.com/nagakiran/kickstart.nvim).

## Install

```sh
git clone https://github.com/nagakiran/dotfiles ~/dotfiles
~/dotfiles/install.sh all     # deps, zsh, links, tmux
```

| Step | What it does |
|---|---|
| `deps` | zsh, tmux, tig, jq, bc, git-lfs and qpdf from Homebrew or apt (`--no-install-recommends`, and `NEEDRESTART_MODE=l` so apt never restarts a server's services). On Linux also fzf 0.53+ (a `~/.fzf` clone, apt's is too old), zoxide and yazi + `ya` (static release builds) into `~/.local/bin`. On macOS a tool already on `PATH` counts as installed. |
| `zsh` | oh-my-zsh, the powerlevel10k theme and the fzf-tab plugin |
| `links` | the symlinks in `links.txt`, plus an empty `~/.gitconfig` if there is none |
| `tmux` | tpm and every `@plugin` in `.tmux.conf`, cloned directly (no tmux server is started or reloaded), and tmux-fingers' binary unless one is on `PATH` |

`links` never replaces a real file: move it aside and rerun. Lines from an old `~/.bashrc` that only that machine needs (a PATH entry, an envman or krew hook) belong in a `local.d` file (below). `DRY_RUN=1` shows what any step would do, and every step is idempotent. `install.sh` does not change your login shell; it prints the `chsh` command when zsh is not it.

Neovim and what it needs (Node, pyenv, tree-sitter, Go) are installed by the nvim repo's `scripts/install-deps.sh`, or remotely by its `:RemoteSetup`.

## Layout

| Path | What |
|---|---|
| `.bashrc` | Shared by bash and zsh (`.zshrc` sources it) |
| `.zshrc`, `.p10k.zsh`, `config.zsh` | zsh with oh-my-zsh and powerlevel10k; `config.zsh` is oh-my-zsh's custom file |
| `shell/aliases.sh` | PATH, exports and aliases every machine gets |
| `.gitconfig` | Shared git settings, linked as `~/.config/git/config` |
| `.tmux.conf`, `.tigrc`, `.config/yazi`, `.bc`, `.bcrc`, `.jq`, `.agignore` | Tool configs |

Optional tools are skipped when missing (zoxide, gcloud, nvm, pyenv, MacVim), so a fresh box starts without errors.

## Installing out of the way

The shell files take their locations from the usual variables when set (`XDG_CONFIG_HOME`, `ZDOTDIR`, `ZSH`, `NVM_DIR`, `PYENV_ROOT`, `GOPATH`, `CARGO_HOME`, `TMUX_PLUGIN_MANAGER_PATH`), and `install.sh` installs wherever `HOME` points, with `NO_SYSTEM_PACKAGES=1` leaving brew/apt alone. Together these allow a private copy on an account other people share, without touching that account's own config; my Neovim config's `:RemoteDotfiles!` does exactly that.

## Machine-specific and private additions

Nothing personal goes in this repo. Instead:

- `~/.config/shell/local.d/*.sh` is sourced at the end of `.bashrc` (bash and zsh); `*.zsh` files there are sourced at the end of `.zshrc`.
- `~/.gitconfig` holds `user.name`, `user.email`, credential helpers and work URL rewrites. Git reads it after `~/.config/git/config`, so it overrides the shared settings, and `git config --global` writes to it. `install.sh` creates an empty one if there is none, so those writes never land in this repo.
- `~/.secrets` (never committed) is sourced early by `.bashrc` for tokens a shell needs.

A private overlay repo can provide all three by linking its own files there. Mine does, and also keeps the scripts and data that only make sense on my own machines.
