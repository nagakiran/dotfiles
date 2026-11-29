# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# As sometimes, when running bash test scripts (bats,shunit2) its launching zsh and giving an error
[ -n "$ZSH" ] && if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH
# To use ruby from homebrew and make ruby gem bins accessible
export PATH=~/.fzf/bin:$HOME/Library/Python/3.12/bin:/opt/homebrew/opt/ruby/bin:/opt/homebrew/lib/ruby/gems/3.3.0/bin:$HOME/.gem/ruby/3.3.0/bin:$PATH

# Where this repo is checked out (the directory ~/.zshrc links into); .bashrc uses it too
export DOTFILES="${DOTFILES:-${${(%):-%x}:A:h}}"

# Disable 'Would you like to check for updates' prompt
# DISABLE_AUTO_UPDATE="true"
# Path to your Oh My Zsh installation.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Cross-check and add if still needed ??
bindkey -v
# To disable Ctrl-t mapping that by default populates the lsit of files/directories
export FZF_CTRL_T_COMMAND=
# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git vi-mode fzf-tab fzf)
# nvm removed — lazy-loaded below to avoid ~1.3s startup hit
# plugins=(git)

[ -f "$ZSH/oh-my-zsh.sh" ] && source $ZSH/oh-my-zsh.sh

# nvm setup — lazy-loads nvm CLI but eagerly adds default node bin to PATH
# The eager PATH addition ensures node/npm/npx work in non-interactive shells
# (e.g., Claude Code's Bash tool) without needing the lazy-load shell functions.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [[ -f "$NVM_DIR/alias/default" ]]; then
  _nvm_ver=$(< "$NVM_DIR/alias/default")
  while [[ -f "$NVM_DIR/alias/$_nvm_ver" ]]; do
    _nvm_ver=$(< "$NVM_DIR/alias/$_nvm_ver")
  done
  # Glob-expand partial versions (e.g., "v22" → "v22.21.1")
  _nvm_bins=("$NVM_DIR/versions/node/${_nvm_ver}"*/bin(/N))
  (( ${#_nvm_bins} > 0 )) && export PATH="${_nvm_bins[-1]}:$PATH"
  unset _nvm_ver _nvm_bins
fi
_nvm_lazy_load() {
  unset -f nvm node npm npx yarn
  [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"
}
nvm()  { _nvm_lazy_load; nvm  "$@"; }
node() { _nvm_lazy_load; command node "$@"; }
npm()  { _nvm_lazy_load; command npm  "$@"; }
npx()  { _nvm_lazy_load; command npx  "$@"; }
yarn() { _nvm_lazy_load; command yarn "$@"; }

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# fzf keybindings handled by oh-my-zsh fzf plugin above

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f "${ZDOTDIR:-$HOME}/.p10k.zsh" ]] || source "${ZDOTDIR:-$HOME}/.p10k.zsh"

# https://unix.stackexchange.com/questions/555619/invoking-external-editor-from-vi-command-line-editing-mode-in-zsh
autoload edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

# Not needed as sourcing (fzf --zsh)
# [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Load .bashrc like aliases/custom functions
. "$DOTFILES/.bashrc"

# As getting error in ledger (Error: No argument provided for --pager)
export PAGER=less
alias ls='ls --color'

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# Somehow ls colors are not showing up properly in iTerm2 especially directory to be shown in cyan but not happening
export LSCOLORS=gxfxcxdxbxegedabagacad
# gh copilot aliases — cached to avoid ~2.3s subprocess spawn per shell
_GH_COPILOT_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/shell/gh-copilot.zsh"
if command_exists gh && [[ ! -f "$_GH_COPILOT_CACHE" || "$(command -v gh)" -nt "$_GH_COPILOT_CACHE" ]]; then
  mkdir -p "$(dirname "$_GH_COPILOT_CACHE")"
  gh copilot alias -- zsh > "$_GH_COPILOT_CACHE"
fi
[[ -f "$_GH_COPILOT_CACHE" ]] && source "$_GH_COPILOT_CACHE"
unset _GH_COPILOT_CACHE

command_exists zoxide && eval "$(zoxide init zsh)"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
# Check if openjdk@23 is installed
if [ -d "/opt/homebrew/opt/openjdk@23" ]; then
    export PATH="/opt/homebrew/opt/openjdk@23/bin:$PATH"
    export CPPFLAGS="-I/opt/homebrew/opt/openjdk@23/include"
# Otherwise, check if openjdk@21 is installed
elif [ -d "/opt/homebrew/opt/openjdk@21" ]; then
    export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
    export CPPFLAGS="-I/opt/homebrew/opt/openjdk@21/include"
fi

# Disable bell/sound on completion
unsetopt LIST_BEEP
unsetopt BEEP        # disable all zsh beeps (zle bell)

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH="$HOME/.local/bin:$PATH"
if command_exists brew && [ -f "$(brew --prefix)/share/google-cloud-sdk/path.zsh.inc" ]; then
  source "$(brew --prefix)/share/google-cloud-sdk/path.zsh.inc"
  source "$(brew --prefix)/share/google-cloud-sdk/completion.zsh.inc"
fi

# zsh-only machine- or person-specific layers (local.d/*.sh already ran via .bashrc)
for _local_rc in "${XDG_CONFIG_HOME:-$HOME/.config}"/shell/local.d/*.zsh(N); do
  source "$_local_rc"
done
unset _local_rc
