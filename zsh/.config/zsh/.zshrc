# Use XDG dirs
[ -d "$XDG_CACHE_HOME"/zsh ] || mkdir -p "$XDG_CACHE_HOME"/zsh
[ -d "$XDG_STATE_HOME"/zsh ] || mkdir -p "$XDG_STATE_HOME"/zsh

# Use Homebrew from $HOME if available
if [[ -f "$HOME/homebrew/bin/brew" ]] then
  export PATH=$HOME/homebrew/bin:$PATH
fi

# Set Brew Environment variables
if command -v brew 2>&1 >/dev/null; then
  eval "$(brew shellenv)"
fi

# Setup Prompt
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.config/zsh/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
[[ ! -f ~/.config/zsh/.p10k.zsh ]] || source ~/.config/zsh/.p10k.zsh
source /usr/local/share/powerlevel10k/powerlevel10k.zsh-theme

# Sessions
export SHELL_SESSION_DIR=$XDG_STATE_HOME/zsh/sessions
export SHELL_SESSION_FILE=$SHELL_SESSION_DIR/$TERM_SESSION_ID

# Configure History
unset HISTFILE

# Setup Zinit
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Load Zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add Zsh plugins
zinit light zsh-users/zsh-completions

# Add Snippets
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found

# Load Completions
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME"/zsh/zcompdump-$ZSH_VERSION
zinit cdreplay -q

# Load Plugins after Completions (lazy-loaded for performance)
zinit ice wait"0" atload'_zsh_autosuggest_start' lucid
zinit light zsh-users/zsh-autosuggestions

zinit ice wait"1" lucid
zinit light zsh-users/zsh-syntax-highlighting

zinit ice wait"2" lucid
zinit light Aloxaf/fzf-tab

zinit ice wait"2" lucid
zinit light atuinsh/atuin

# Completion Styling
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME"/zsh/zcompcache
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --all --tree --icons --level=1 --git-ignore --ignore-glob=.DS_Store --group-directories-first --sort=accessed --color=always $realpath 2>/dev/null || ls -1a --color $realpath'
zstyle ':fzf-tab:complete:cd:*' fzf-flags --height=~100% --preview-window=right:65%
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --all --tree --icons --level=1 --git-ignore --ignore-glob=.DS_Store --group-directories-first --sort=accessed --color=always $realpath 2>/dev/null || ls -1a --color $realpath'
zstyle ':fzf-tab:complete:*:*' fzf-preview 'bat --color=always --style=plain --line-range=:500 $realpath 2>/dev/null || eza --all --tree --icons --level=1 --git-ignore --ignore-glob=.DS_Store --group-directories-first --color=always $realpath 2>/dev/null || ls -1a --color $realpath'

# Shell integrations
source <(fzf --zsh)
source <(zoxide init --cmd cd zsh)
source <(mise activate zsh)

# Load Extras
setopt nullglob
for fragment in "$ZDOTDIR/.zshrc-"* "$XDG_CONFIG_HOME/shell/shell.d/"*; do
  [ -f "$fragment" ] && source "$fragment"
done
unsetopt nullglob
