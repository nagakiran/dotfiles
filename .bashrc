# .bashrc
#/usr/local/bin/bash
#
# Shared by bash and zsh (.zshrc sources it). Machine- or person-specific additions go in
# ~/.config/shell/local.d/*.sh, sourced at the end, so this file stays the same everywhere.

# Interactive shells only. bash also reads this file for `ssh host command`, where it would only
# slow every remote command down and print stty errors (and could break scp).
case $- in
	*i*) ;;
	*) return ;;
esac

# OSTYPE -> [linux-android|darwin|linux-gnu]
# linx-gnu for both CentOS|Ubuntu
# cat /etc/os-release
#
# For profiling loading time of .bashrc
# PS4='+ $(/usr/local/bin/gdate "+%s.%N")\011 '
# exec 3>&2 2>/tmp/bashstart.$$.log
# set -x

# Where this repo is checked out; .zshrc sets it before sourcing this file
if [ -z "${DOTFILES:-}" ]; then
	if [ -n "${BASH_SOURCE[0]:-}" ]; then
		DOTFILES="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")")" && pwd)"
	else
		DOTFILES="$HOME/dotfiles"
	fi
fi
export DOTFILES

export PLATFORM=$OSTYPE
export DISTRO=$(cat /etc/os-release 2>/dev/null | grep ^NAME= | cut -d= -f2)

command_exists () {
	command -v "$1" &> /dev/null ;
}
[ -n "$BASH" ] && export BASH_CUSOTM_COMPLETION_DIR=/usr/local/share/bash-completion/completions
[ -n "$BASH" ] && if [[ $PLATFORM == "linux-gnu" ]];then
	BASH_CUSTOM_COMPLETION_DIR=/usr/share/bash-completion/completions
	[ -r /usr/share/bash-completion/bash_completion ] && source /usr/share/bash-completion/bash_completion
fi
[ -n "$BASH" ] && if [[ $PLATFORM =~ darwin* ]];then
	[ -r /usr/local/share/bash-completion/bash_completion ] && source /usr/local/share/bash-completion/bash_completion
fi

### Definining it here as bash_completion unsets have at the end of script
# This function checks whether we have a given program on the system.
# No need for bulky functions in memory if we don't.
#
##have()
##{
##		# unset variable "have" if exists
##    unset -v have
##    # Completions for system administrator commands are installed as well in
##    # case completion is attempted via `sudo command ...'.
##    PATH=$PATH:/sbin:/usr/sbin:/usr/local/sbin type $1 &>/dev/null &&
##    have="yes"
##}
# This function checks whether we have a given program on the system.
#
##_have()
##{
##    # Completions for system administrator commands are installed as well in
##    # case completion is attempted via `sudo command ...'.
##    PATH=$PATH:/usr/sbin:/sbin:/usr/local/sbin type $1 &>/dev/null
##}
###########

HOSTNAME=$(hostname)
HOST=$(uname)

#Add at the begining else it may override some bash bind keys
# [x] Facing issue with zsh completion as fzf keybindings are being overriden by vi mode key bindings??
[ -n "$BASH" ] && set -o vi
# [ -n "$ZSH_VERSION" ] && bindkey -v
# Source global definitions
# [ ] Why it's needed??
# if [ -f /etc/bashrc ]; then
# 	. /etc/bashrc
# fi
if [ -f ~/.mybashrc ]; then
    source ~/.mybashrc
fi
# Machine-local secrets (passwords, tokens, API keys) — never committed
[ -f "$HOME/.secrets" ] && source "$HOME/.secrets"
# Aliases and base exports shared by every machine
# shellcheck source=shell/aliases.sh
[ -f "$DOTFILES/shell/aliases.sh" ] && source "$DOTFILES/shell/aliases.sh"

export BC_ENV_ARGS=~/.bc

# Not using ctags now
# alias ctags1="ctags --extra=+f --langdef=file --langmap='file:.inc,c:.afl' -R"
# alias sctags="sudo ctags --extra=+f --langdef=file --langmap='file:.inc,c:.afl' -R"

# alias punch="python ~/bin/Punch.py"
# alias td="~/bin/todo.sh"
# function bc {
# bc ~/.bcrc << EOF
# $@
# EOF
# }

alias locate="locate -i"
#alias vim="vimx"
#alias rm='trash-put'
#alias rm='rm -i'
#alias cp='cp -i'
#alias mv='mv -i'
# If this variable exists then single word simple commands without redirections are treated as candidates for resumption of an existing job.
set auto_resume

#NODE_PATH='/usr/local/lib/jsctags:${NODE_PATH}'

# alias vim=/usr/local/bin/vim
# [ ] Why changed EDITOR to nvim in termux??
export EDITOR=nvim

# [ ] Which tools needs this??
# export NNTPSERVER=news.gmane.org

#Disable Ctrl-S/Ctrl-Q mappings such that they can be re-mapped like in Screen for switching windows
# [ ] Cross-check if needed for zsh
[ -n "$BASH" ] && [ -t 0 ] && stty -ixon
# export IGNOREEOF=1        #To ignore Ctrl-D generally which will logout
# It's executing while sourcing .bashrc because of command substituion??
# alias git-root='cd $(git rev-parse --show-cdup)'
# colorful cat
alias ccat='pygmentize -g -O style=colorful,linenos=1'

if [ -f ~/custom/.bashrc ]; then
    source ~/custom/.bashrc
fi

# Not need to load in zsh as enabled "nvm" plugin in ohMyzsh
# zsh sets NVM_DIR (and lazy-loads nvm) before sourcing this file; bash needs the default here
[ -n "$BASH" ] && export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[ -n "$BASH" ] && [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -n "$BASH" ] && if command_exists nvm; then
	export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
	[ -n "$BASH" ] && [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
	# Lets keep nvm alias default as 18 and re-visit whenever needed adding conditionals
	# It's printing a console error message and why to mark it as default for every shell
	# nvm alias default v18
fi

# Add completion scripts to load
autoCompletionsToLoad=(task.sh ssh)

[ -n "$BASH" ] && for currScript in "${autoCompletionsToLoad[@]}"; do
	scriptPath=$BASH_CUSOTM_COMPLETION_DIR/$currScript
	if [ -f  "$scriptPath" ]; then
		source "$scriptPath"
	fi
done

# source ~/.bash_completion.d/task.sh
# Avoid copying bash completion files and instead refer from /usr/local/share/bash-completion
# source ~/.bash_completion.d/task.sh

# export LUA_PATH='$HOME/.luarocks/share/lua/5.3/?.lua;...'
# export LUA_CPATH='$HOME/.luarocks/lib/lua/5.3/?.so;...'
# export PATH='$HOME/.luarocks/bin:/usr/local/bin:...'
export LUA_PATH="$HOME/.luarocks/share/lua/5.1/?.lua;$HOME/.luarocks/share/lua/5.1/?/init.lua;/usr/local/Cellar/luarocks/3.0.1/share/lua/5.1/?.lua;/usr/local/share/lua/5.1/?.lua;/usr/local/share/lua/5.1/?/init.lua;/usr/local/lib/lua/5.1/?.lua;/usr/local/lib/lua/5.1/?/init.lua;./?.lua;./?/init.lua"
export LUA_CPATH="$HOME/.luarocks/lib/lua/5.1/?.so;/usr/local/lib/lua/5.1/?.so;/usr/local/lib/lua/5.1/loadall.so;./?.so"
# Tweak the path to access go binaries
export PATH=${GOPATH:-$HOME/go}/bin:$HOME/.luarocks/bin:$PATH

#Perl executables [Add back listing the perl utilities needed]
# export PATH=$PATH:'/usr/local/Cellar/perl/5.28.1/bin'
#C-n is reserved for navigating through search results in marker?? Doesn't look so
export MARKER_KEY_MARK="\C-k"
export MARKER_KEY_GET="\C-@"
export MARKER_KEY_NEXT_PLACEHOLDER="\C-q"	
[[ -s "$HOME/.local/share/marker/marker.sh" ]] && source "$HOME/.local/share/marker/marker.sh"

# using fzf git instllation instead of the one installed via brew
[ -n "$BASH" ] &&  [ -f ~/.fzf.bash ] && source ~/.fzf.bash
# [ -f /usr/local/etc/profile.d/autojump.sh ] && . /usr/local/etc/profile.d/autojump.sh
# fzf path completions
[ -n "$BASH" ] &&  complete -o bashdefault -o default -o nospace -F _fzf_path_completion npm
# start:fzf
[ -n "$BASH" ] && export FZF_DEFAULT_COMMAND='fd --type f'
# end:fzf
# fasd removed — replaced by zoxide (already configured in .zshrc) which is faster
# and provides the same `z` directory jumping without the 2.3s _fasd_preexec hook

alias mvim='/Applications/MacVim.app/Contents/MacOS/Vim'

# Takes time to load and lazy load whenever required
# if command_exists brew ; then
# 	source <(kubectl completion bash)
# fi

[ -n "$BASH" ] && complete -C '/usr/local/bin/aws_completer' aws

# Added by serverless binary installer
export PATH="$HOME/.serverless/bin:$PATH"

# For Anaconda
# export PATH=/usr/local/anaconda3/bin:$PATH
# export PATH=$HOME/opt/anaconda3/bin:$PATH

# We shouldn't be using pyenv at the global level..else default python is loading from shim??
# https://github.com/pyenv/pyenv-virtualenv
export PATH="${PYENV_ROOT:-$HOME/.pyenv}/bin:$PATH"
# Cache pyenv init output — regenerates when pyenv binary changes
# pyenv virtualenv-init is intentionally excluded: its _pyenv_virtualenv_hook
# runs `pyenv sh-activate` after every command, adding ~4s per prompt.
# Use `pyenv activate <name>` manually when needed.
# pyenv emits code for the shell it is asked for, and this file runs in bash and zsh: one cache each
_PYENV_SH=$([ -n "${ZSH_VERSION:-}" ] && echo zsh || echo bash)
_PYENV_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/shell/pyenv-init.$_PYENV_SH"
if command_exists pyenv && [[ ! -f "$_PYENV_CACHE" || "$(command -v pyenv)" -nt "$_PYENV_CACHE" ]]; then
	mkdir -p "$(dirname "$_PYENV_CACHE")"
	{
		pyenv init --path "$_PYENV_SH"
		pyenv init - "$_PYENV_SH"
	} > "$_PYENV_CACHE"
fi
[[ -f "$_PYENV_CACHE" ]] && source "$_PYENV_CACHE"
unset _PYENV_CACHE _PYENV_SH

# Byobu is an enhancement for the GNU Screen terminal multiplexer[2] or tmux[3] used with the GNU/Linux operating system that can be used to provide on-screen notification or status, and tabbed multi-window management. It is intended to improve terminal sessions when users connect to remote servers.
# From catalina update
export BYOBU_PREFIX=/usr/local

export TERM=xterm-256color
# export PATH=$HOME/Library/Python/3.9/bin:$PATH
# export PATH=$HOME/Library/Python/2.7/bin:$PATH

# Created by `pipx` on 2021-10-05 10:09:06. Ahead of the system dirs, not after: on Linux,
# install.sh puts newer fzf/zoxide/yazi (and a tmux built from source) here to beat apt's.
export PATH="$HOME/.local/bin:$PATH"
# Go from the official tarball (go.dev/doc/install); Homebrew's go is already on PATH
[ -d /usr/local/go/bin ] && export PATH="/usr/local/go/bin:$PATH"

[ -n "$BASH" ] && if command_exists pipx; then
	eval "$(register-python-argcomplete pipx)"
fi

# skip warnings "Browserlist: caniuse-lite is outdated" 
export BROWSERSLIST_IGNORE_OLD_DATA=true

# Check if the current environment is termux
is_termux() {
	echo $SHELL | grep termux &> /dev/null ;
}
if ! is_termux; then 
	# https://github.com/nvbn/thefuck
	# eval $(thefuck --alias)
	# To make it compatible with termux, specifying the SHELL explicitly
	# eval $(TF_SEHLL=bash thefuck --alias)
	# As "thefuck --alias" taking around 300ms, embedding the output directly below
	function fuck () {
		TF_PYTHONIOENCODING=$PYTHONIOENCODING;
		export TF_SHELL=bash;
		export TF_ALIAS=fuck;
		export TF_SHELL_ALIASES=$(alias);
		export TF_HISTORY=$(fc -ln -10);
		export PYTHONIOENCODING=utf-8;
		TF_CMD=$(
				thefuck THEFUCK_ARGUMENT_PLACEHOLDER "$@"
		) && eval "$TF_CMD";
		unset TF_HISTORY;
		export PYTHONIOENCODING=$TF_PYTHONIOENCODING;
		history -s $TF_CMD;
}
fi

#To enable solarized colors for ls
[ -n "$BASH" ] && command_exists dircolors && eval "$(dircolors "$DOTFILES/.dircolors/dircolors.ansi-light")"
alias ls='ls --color=auto'


is_termux() {
	echo $SHELL | grep termux &> /dev/null ;
}

if command_exists brew ; then
	# Disable this behaviour by setting HOMEBREW_NO_INSTALL_CLEANUP.
  # Deletes all previous version installations (like python)
	export HOMEBREW_NO_INSTALL_CLEANUP=1
	export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
  # echo "Updating brew packages"
# else
	# echo "brew executable not found"
fi

if [ -d "$HOME/Library/Android/sdk" ]; then
  export ANDROID_HOME=$HOME/Library/Android/sdk                       # Android Studio default install
elif [ -d "/opt/homebrew/share/android-commandlinetools" ]; then
  export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools    # brew install android-commandlinetools (Apple Silicon)
elif [ -d "/usr/local/share/android-sdk" ]; then
  export ANDROID_HOME=/usr/local/share/android-sdk                   # brew install android-sdk (Intel)
fi
if [ -n "$ANDROID_HOME" ]; then
  export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin
fi

# BEGIN_KITTY_SHELL_INTEGRATION
[ -n "$BASH" ] && if test -n "$KITTY_INSTALLATION_DIR" -a -e "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"; then source "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"; fi
# END_KITTY_SHELL_INTEGRATION


# Start - Google Cloud #
# if [ -f ~/patches/sa-gcloud-private-key.json ]; then
	# Not needed as default credentials are set in ~/.config/gcloud/application_default_credentials.json
	# export GOOGLE_APPLICATION_CREDENTIALS=~/patches/sa-gcloud-private-key.json
# fi
# End - Google Cloud #

# [ ] Added by which application ??
# Generated for envman. Do not edit.
# [ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"
# Enable back whenever needed list the utils needed
# if command_exists rbenv ; then
# 	eval "$(rbenv init -)"
# 	export PATH="$HOME/.rbenv/bin:$PATH"
# fi
# Most of the tools refer this environment variable to look for config files, setting it to be consistent across Linux/Mac
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

# Disabling logging thats needed for profiling
# set +x
# exec 2>&3 3>&-
[ -f "${CARGO_HOME:-$HOME/.cargo}/env" ] && . "${CARGO_HOME:-$HOME/.cargo}/env"

# Machine- or person-specific layers (a private dotfiles overlay links its files here).
# *.sh runs in bash and zsh; .zshrc additionally sources local.d/*.zsh at its end.
# Listed rather than globbed: an unmatched glob is an error in zsh, which sources this file too.
_local_dir="$XDG_CONFIG_HOME/shell/local.d"
if [ -d "$_local_dir" ]; then
	for _local_rc in $(command ls -1 "$_local_dir" 2>/dev/null | grep '\.sh$'); do
		# shellcheck source=/dev/null
		[ -f "$_local_dir/$_local_rc" ] && source "$_local_dir/$_local_rc"
	done
fi
unset _local_rc _local_dir
