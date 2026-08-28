HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt AUTO_CD CORRECT

export PATH='/home/nick/.local/bin':$PATH

bindkey -e                              # Emacs-Keymap (Ctrl+A, Ctrl+E, ...)

bindkey "^[[3~"   delete-char           # Entf
bindkey "^[[1;5C" forward-word          # Ctrl+Rechts
bindkey "^[[1;5D" backward-word         # Ctrl+Links
bindkey "^[[1;3C" forward-word          # Alt+Rechts
bindkey "^[[1;3D" backward-word         # Alt+Links
bindkey "^[[H"    beginning-of-line     # Home
bindkey "^[[F"    end-of-line           # End
bindkey "^[[3;5~" kill-word             # Ctrl+Entf
bindkey "^H"      backward-kill-word    # Ctrl+Backspace
bindkey "^[[5~"   history-search-backward   # PgUp
bindkey "^[[6~"   history-search-forward    # PgDn

autoload -Uz select-word-style
select-word-style bash

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# fzf-Integration
source /usr/share/fzf/key-bindings.zsh
source /usr/share/fzf/completion.zsh

alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lah'
alias vim='nvim'
alias lg='lazygit'
alias pacclean='sudo paccache -r && pacman -Qdtq | sudo pacman -Rns -'

eval "$(starship init zsh)"

ZSH_AUTOSUGGEST_STRATEGY=completion

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[arg0]='fg=15,bold'
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
