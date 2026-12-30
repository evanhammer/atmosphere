#!/bin/zsh

# If you come from bash you might have to change your $PATH.
export PATH=$HOME/bin:/usr/local/bin:$PATH:$HOME/.local/bin

# postgres
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"

# Set locale settings for proper character rendering
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# python
export PATH="/usr/local/opt/python/libexec/bin:$PATH"

# pnpm
export PNPM_HOME="/Users/evanhammer/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Initialize NVM before Antigen/OhMyZsh to ensure correct Node/npm is found
if ! (( $+functions[nvm] )); then
  export NVM_DIR="$HOME/.nvm"
  [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
fi

ZSH_DISABLE_COMPFIX=true # to avoid permissioning conflict with Homebrew
# Path to your oh-my-zsh installation.
export ZSH="/Users/evanhammer/.oh-my-zsh"

ZSH_THEME="spaceship"

# Spaceship theme configuration
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_PROMPT_SEPARATE_LINE=false
SPACESHIP_PACKAGE_SHOW=false
SPACESHIP_NODE_SHOW=false
SPACESHIP_DOCKER_SHOW=false
SPACESHIP_VENV_SHOW=false
SPACESHIP_GCLOUD_SHOW=false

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

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Disable completion waiting dots
COMPLETION_WAITING_DOTS="false"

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
HIST_STAMPS="yyyy-mm-dd"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(brew git nvm heroku postgres node npm zsh-autosuggestions)

source $ZSH/oh-my-zsh.sh

# User configuration

# History configuration
# Disable shared history between terminal sessions
# This means each terminal window will maintain its own independent command history
unsetopt share_history

# Pass a glob that matches nothing through unchanged, as bash does. Otherwise an
# unquoted `grep --include=*.ts` fails before it searches.
setopt no_nomatch

# Increase file descriptor limit for development tools
# This is particularly useful for Node.js applications and development servers
ulimit -n 10000

# tab to use auto suggest
bindkey '^ ' autosuggest-accept

# don't automatically upgrade auto-update casks
export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
brewup() {
  brew update || return
  local leaves=$(brew leaves --installed-on-request)
  if [[ -n "$leaves" ]]; then
    brew upgrade ${(f)leaves} || return
  else
    echo "Nothing user-requested to upgrade."
  fi
  brew cleanup && brew autoremove
}

# export MANPATH="/usr/local/man:$MANPATH"

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi
export EDITOR='vim'

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
if [ -f ~/.alias ]; then
    . ~/.alias
fi

if [ -f ~/.projects ]; then
    . ~/.projects
fi

# switch node version for package.json
# https://johnlindquist.com/automatically-switch-node-versions-based-on-your-packagejson-and-precmd-in-zsh/
chpwd(){
  if [ -f package.json ]
  then
    local nodeVersion nodeMajor
    nodeVersion=$(jq -r '.engines.node | select(.!=null)' package.json)
    # extract the first run of digits as the major version, so semver
    # ranges like ">=24", "^20.10", or "24.0.0" all resolve to a bare major
    nodeMajor=$(print -r -- "$nodeVersion" | grep -oE '[0-9]+' | head -1)
    if [[ -n "$nodeMajor" && "$(nvm current)" != v${nodeMajor}.* ]]
    then
      echo "found $nodeVersion in package.json engine"
      nvm use "$nodeMajor"
    fi
  fi
}

# shortcut to switch worktrees
# cd to a worktree by path suffix
gwc(){
  local dir=$(git worktree list | awk '{print $1}' | grep "$1")
  if [ -n "$dir" ]; then
    cd "$dir"
  else
    echo "No worktree matching '$1'"
  fi
}

export AGENT_BROWSER_IDLE_TIMEOUT_MS=1800000

# Resend CLI
export PATH="$HOME/.resend/bin:$PATH"

# sentry
fpath=("/Users/evanhammer/.local/share/zsh/site-functions" $fpath); if [[ -o interactive ]]; then if ! (( $+functions[compdef] )); then autoload -Uz compinit; compinit; fi; autoload -Uz _sentry; compdef _sentry sentry; fi
