#!/usr/bin/env bash
# install.sh — link these dotfiles into $HOME and install the tools they configure.
#
# Usage: ./install.sh [step...]          (no step: links)
#   deps    zsh, tmux, tig, jq, bc, git-lfs, qpdf from brew/apt; fzf, zoxide and yazi (+ ya) from
#           their releases on Linux, where apt's are missing or too old (into ~/.local/bin)
#   zsh     oh-my-zsh, the powerlevel10k theme and the fzf-tab plugin that .zshrc loads
#   links   symlink everything in links.txt (never overwrites a real file; replaces old symlinks)
#   tmux    tpm and the plugins .tmux.conf lists (after links, which provides .tmux.conf)
#   all     deps, zsh, links, tmux
# Environment: DRY_RUN=1 prints what would change; BIN_DIR (default ~/.local/bin); NO_SYSTEM_PACKAGES=1
# lists missing brew/apt packages instead of installing them (a guest install on a shared account).
# Every step is idempotent; a failure is reported and the rest still run.
#
# Personal or machine-specific additions go in ~/.config/shell/local.d/ (*.sh for bash and zsh,
# *.zsh for zsh only) and ~/.gitconfig; a private overlay repo can link its files there.
# Neovim's config is separate: https://github.com/nagakiran/kickstart.nvim (scripts/install-deps.sh).

if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
	echo "Run this script, do not source it: bash ${BASH_SOURCE[0]}" >&2
	return 1
fi
set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN="${DRY_RUN:-}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
# fzf-tab and oh-my-zsh's fzf plugin use `fzf --zsh` (0.48+); apt's fzf is 0.29 on 22.04
FZF_MIN_VERSION=0.53
failed=()
export PATH="$BIN_DIR:$HOME/.fzf/bin:$PATH"

log() { printf '==> %s\n' "$*"; }
ok() { printf '    ok   %s\n' "$*"; }
skip() { printf '    skip %s\n' "$*"; }
fail() {
	printf '    FAIL %s\n' "$*" >&2
	failed+=("$*")
}
run() {
	if [[ -n "$DRY_RUN" ]]; then
		printf '    + %s\n' "$*"
		return 0
	fi
	"$@"
}

# link <source> <dest>: idempotent; refuses to replace a real file or directory
link() {
	local src="$1" dst="$2"
	[[ -e "$src" ]] || {
		fail "link source missing: $src"
		return 1
	}
	if [[ -L "$dst" ]]; then
		[[ "$(readlink "$dst")" == "$src" ]] && {
			skip "$dst"
			return 0
		}
		log "relinking $dst (was -> $(readlink "$dst"))"
	elif [[ -e "$dst" ]]; then
		fail "$dst exists and is not a symlink; move it aside (or into a local.d file) and rerun"
		return 1
	fi
	run mkdir -p "$(dirname "$dst")" && run ln -sfn "$src" "$dst" && ok "$dst -> $src"
}

step_links() {
	log "links"
	local src dst
	while read -r src dst <&3; do
		[[ -z "$src" || "$src" == \#* ]] && continue
		link "$DOTFILES/$src" "${dst/#\~/$HOME}"
	done 3<"$DOTFILES/links.txt"
	# ~/.config/shell/local.d is left alone: a private repo may link it as a whole directory
	# `git config --global` writes to ~/.gitconfig when it exists, else to ~/.config/git/config,
	# which is this repo's file; a real ~/.gitconfig keeps identity and tokens out of it
	if [[ ! -e "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
		if [[ -n "$DRY_RUN" ]]; then
			printf '    + create %s\n' "$HOME/.gitconfig"
		else
			printf '# Machine-local git settings (identity, credentials); shared ones: ~/.config/git/config\n' >"$HOME/.gitconfig" &&
				ok "$HOME/.gitconfig (empty, for user.name/user.email)"
		fi
	fi
}

# git clone, or skip when the directory is already there
clone() {
	[[ -d "$2" ]] && {
		skip "$2"
		return 0
	}
	run git clone --depth 1 --quiet "$1" "$2" && ok "$2" || fail "git clone $1"
}

step_zsh() {
	log "oh-my-zsh, powerlevel10k, fzf-tab"
	if ! have zsh; then
		[[ -n "${NO_SYSTEM_PACKAGES:-}" ]] && printf '    note zsh is not installed; bash gets these dotfiles meanwhile\n' ||
			fail "zsh is not installed (apt install zsh / brew install zsh)"
	fi
	local zsh_dir="${ZSH:-$HOME/.oh-my-zsh}"
	if [[ -f "$zsh_dir/oh-my-zsh.sh" ]]; then
		skip "$zsh_dir"
	else
		# The links step may already have made $zsh_dir/custom (for config.zsh), so merge into it
		local tmp="$zsh_dir.install.$$"
		run git clone --depth 1 --quiet https://github.com/ohmyzsh/ohmyzsh.git "$tmp" &&
			run mkdir -p "$zsh_dir" && run cp -R "$tmp/." "$zsh_dir/" && run rm -rf "$tmp" && ok "$zsh_dir" ||
			fail "install oh-my-zsh into $zsh_dir"
	fi
	local custom="${ZSH_CUSTOM:-$zsh_dir/custom}"
	clone https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
	clone https://github.com/Aloxaf/fzf-tab.git "$custom/plugins/fzf-tab"
	command -v fzf >/dev/null || printf '    note fzf and zoxide are optional; .zshrc skips what is missing\n'
}

have() { command -v "$1" >/dev/null 2>&1; }
version_ge() { [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" == "$2" ]]; }
case "$(uname -s)" in
	Darwin) os=mac ;;
	Linux) have apt-get && os=apt || os=linux ;;
	*) os=other ;;
esac
# root on a server has no sudo to go through (and may not have sudo at all)
sudo_() { if [[ $(id -u) -eq 0 ]]; then run "$@"; else run sudo "$@"; fi; }

pkg_install() {
	local p missing=()
	# A guest install on a shared account (NO_SYSTEM_PACKAGES=1) leaves system packages alone
	if [[ -n "${NO_SYSTEM_PACKAGES:-}" ]]; then
		# Installed means the package where dpkg can tell (ca-certificates is no command), else the command
		for p in "$@"; do
			if [[ "$os" == apt ]]; then dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); else have "$p" || missing+=("$p"); fi
		done
		[[ ${#missing[@]} -eq 0 ]] && skip "packages: $*" ||
			printf '    note NO_SYSTEM_PACKAGES: not installing %s (ask an admin, or do without)\n' "${missing[*]}"
		return 0
	fi
	case "$os" in
		mac)
			have brew || {
				fail "Homebrew not installed: https://brew.sh"
				return 1
			}
			# A command already on PATH counts (macOS's own zsh, an fzf from ~/.fzf): no second copy
			for p in "$@"; do have "$p" || brew list --formula "$p" >/dev/null 2>&1 || missing+=("$p"); done
			[[ ${#missing[@]} -eq 0 ]] && {
				skip "brew: $*"
				return 0
			}
			run brew install "${missing[@]}" || fail "brew install ${missing[*]}"
			;;
		apt)
			for p in "$@"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
			[[ ${#missing[@]} -eq 0 ]] && {
				skip "apt: $*"
				return 0
			}
			# No Recommends: on a headless box they pull in X11 and friends. NEEDRESTART_MODE=l: only
			# list services needing a restart; in its auto mode needrestart would restart them (ssh,
			# etcd, haproxy, ... on a server) as a side effect of installing a shell tool.
			sudo_ env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get update -qq &&
				sudo_ env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get install -y -qq --no-install-recommends "${missing[@]}" ||
				fail "apt-get install ${missing[*]}"
			;;
		*) fail "no package manager support here; install by hand: $*" ;;
	esac
}

# Linux release binaries: <url of a .zip/.tar.gz> <binary name(s) inside it...>, into BIN_DIR
install_release() {
	local url="$1" tmp b
	shift
	if [[ -n "$DRY_RUN" ]]; then
		run curl -fsSL "$url" "-> $BIN_DIR/{$*}"
		return 0
	fi
	tmp="$(mktemp -d)"
	if ! curl -fsSL "$url" -o "$tmp/archive"; then
		rm -rf "$tmp"
		fail "download $url"
		return 1
	fi
	case "$url" in
		*.zip) unzip -q "$tmp/archive" -d "$tmp/x" ;;
		*) mkdir -p "$tmp/x" && tar -xzf "$tmp/archive" -C "$tmp/x" ;;
	esac || {
		rm -rf "$tmp"
		fail "unpack $url"
		return 1
	}
	mkdir -p "$BIN_DIR"
	for b in "$@"; do
		local found
		found="$(find "$tmp/x" -type f -name "$b" | head -1)"
		if [[ -n "$found" ]] && install -m 755 "$found" "$BIN_DIR/$b"; then
			ok "$BIN_DIR/$b"
		else
			fail "$b not found in $url"
		fi
	done
	rm -rf "$tmp"
}

step_deps() {
	log "packages"
	case "$os" in
		# macOS ships bc, unzip and file; Homebrew has current fzf, zoxide and yazi
		mac) pkg_install zsh tmux tig jq git-lfs qpdf fzf zoxide yazi ;;
		*) pkg_install zsh tmux tig jq bc git-lfs qpdf unzip file curl ca-certificates ;;
	esac
	[[ "$os" == mac ]] && return 0

	local arch
	case "$(uname -m)" in
		x86_64 | amd64) arch=x86_64 ;;
		aarch64 | arm64) arch=aarch64 ;;
		*)
			fail "no fzf/zoxide/yazi release wired up for $(uname -m)"
			return 1
			;;
	esac

	log "fzf $FZF_MIN_VERSION+"
	local v
	v="$(have fzf && fzf --version 2>/dev/null | awk '{print $1}')"
	if [[ -n "$v" ]] && version_ge "$v" "$FZF_MIN_VERSION"; then
		skip "fzf $v ($(command -v fzf))"
	else
		# The same ~/.fzf checkout nvim's install-deps.sh and rcfiles use
		if [[ -d "$HOME/.fzf/.git" ]]; then
			run git -C "$HOME/.fzf" pull --ff-only --quiet
		else
			run git clone --depth 1 --quiet https://github.com/junegunn/fzf.git "$HOME/.fzf"
		fi && run "$HOME/.fzf/install" --bin >/dev/null && run mkdir -p "$BIN_DIR" &&
			run ln -sfn "$HOME/.fzf/bin/fzf" "$BIN_DIR/fzf" && ok "fzf -> $BIN_DIR/fzf" || fail "install fzf"
	fi

	log "zoxide"
	if have zoxide; then
		skip "zoxide ($(command -v zoxide))"
	else
		# Its own installer picks the release asset (a static musl build) for this machine
		run sh -c "curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh -s -- --bin-dir '$BIN_DIR' >/dev/null" &&
			ok "zoxide -> $BIN_DIR/zoxide" || fail "install zoxide"
	fi

	log "yazi + ya"
	if have yazi && have ya; then
		skip "yazi ($(command -v yazi))"
	else
		# musl build: static, so Ubuntu 22.04's older glibc is no obstacle
		install_release "https://github.com/sxyazi/yazi/releases/latest/download/yazi-$arch-unknown-linux-musl.zip" yazi ya
	fi
}

step_tmux() {
	log "tmux plugins (tpm)"
	have tmux || {
		fail "tmux is not installed (run the deps step)"
		return 1
	}
	clone https://github.com/tmux-plugins/tpm.git "$HOME/.tmux/plugins/tpm"
	[[ -e "$HOME/.tmux.conf" ]] || {
		fail "no ~/.tmux.conf (run the links step first)"
		return 1
	}
	# What tpm's install_plugins does, without it: that script needs a tmux server which has loaded
	# .tmux.conf, and starting or reloading one here could disturb sessions already open on the box.
	# tpm then loads these at the next tmux start (prefix + I installs any added later).
	local plugin
	while read -r plugin; do
		[[ "$plugin" == tmux-plugins/tpm ]] && continue
		clone "https://github.com/$plugin.git" "$HOME/.tmux/plugins/${plugin##*/}"
	done < <(sed -n -E "s/^[[:space:]]*set(-option)?[[:space:]]+-g[[:space:]]+@plugin[[:space:]]+['\"]([^'\"]+)['\"].*/\2/p" "$HOME/.tmux.conf")

	# tmux-fingers 2.x is a compiled binary its install wizard fetches inside tmux on first use; fetch
	# it now with the wizard's own download step. On success that step runs `tmux source`, which
	# TMUX_TMPDIR points at an empty directory, so a tmux server already running here is not reloaded.
	local fingers="$HOME/.tmux/plugins/tmux-fingers"
	if [[ -f "$fingers/install-wizard.sh" ]]; then
		# The plugin uses a tmux-fingers on PATH (e.g. Homebrew's) before its own bin/
		if have tmux-fingers || [[ -x "$fingers/bin/tmux-fingers" ]]; then
			skip "tmux-fingers binary"
		elif [[ -n "$DRY_RUN" ]]; then
			run "$fingers/install-wizard.sh" download-binary
		else
			local sock
			sock="$(mktemp -d)"
			env TMUX_TMPDIR="$sock" PLATFORM="$(uname -s)" bash "$fingers/install-wizard.sh" download-binary </dev/null >/dev/null 2>&1
			rm -rf "$sock"
			[[ -x "$fingers/bin/tmux-fingers" ]] && ok "tmux-fingers binary" ||
				fail "tmux-fingers binary (no release for $(uname -sm)? its wizard opens in tmux on first use)"
		fi
	fi
}

steps=("$@")
[[ ${#steps[@]} -eq 0 ]] && steps=(links)
[[ " ${steps[*]} " == *" all "* ]] && steps=(deps zsh links tmux)
for s in "${steps[@]}"; do
	case "$s" in
		deps | zsh | links | tmux) "step_$s" ;;
		-h | --help)
			sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
			exit 0
			;;
		*)
			echo "Unknown step: $s (deps, zsh, links, tmux, all)" >&2
			exit 2
			;;
	esac
done

# Not for a guest install (NO_SYSTEM_PACKAGES): the login shell is not ours to change there
[[ -n "$DRY_RUN" || -n "${NO_SYSTEM_PACKAGES:-}" ]] || {
	have zsh && [[ "$(basename "${SHELL:-}")" != zsh ]] && [[ " ${steps[*]} " == *" zsh "* ]] &&
		printf '\nzsh is installed but not your login shell: chsh -s "%s"\n' "$(command -v zsh)"
}

if [[ ${#failed[@]} -gt 0 ]]; then
	printf '\n%d problem(s):\n' "${#failed[@]}" >&2
	printf '  - %s\n' "${failed[@]}" >&2
	exit 1
fi
