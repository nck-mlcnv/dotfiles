HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt AUTO_CD CORRECT

export PATH='/home/nick/.local/bin':$PATH
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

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

# Strg+V fügt die Wayland-Zwischenablage ein (statt quoted-insert). Nur der
# zsh-Prompt ist betroffen, Neovim & Co. bekommen ^V weiterhin selbst. Ohne
# Wayland-Sitzung (SSH, WSL ohne WSLg) bleibt es bei quoted-insert.
if command -v wl-paste >/dev/null; then
	clipboard-paste() {
		if [[ -n $WAYLAND_DISPLAY ]]; then
			LBUFFER+=$(wl-paste --no-newline --type text 2>/dev/null)
		else
			zle quoted-insert
		fi
	}
	zle -N clipboard-paste
	bindkey "^V" clipboard-paste
fi

autoload -Uz select-word-style
select-word-style bash

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

try_source() {
	for f in "$@"; do
		[[ -f "$f" ]] && source "$f" && return
	done
}

# fzf-Integration
try_source /usr/share/fzf/key-bindings.zsh /usr/share/doc/fzf/examples/key-bindings.zsh
try_source /usr/share/fzf/completion.zsh /usr/share/doc/fzf/examples/completion.zsh

alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lah'
command -v nvim >/dev/null && alias vim='nvim'
command -v lazygit >/dev/null && alias lg='lazygit'
command -v pacman >/dev/null && alias pacclean='sudo paccache -r && pacman -Qdtq | sudo pacman -Rns -'

command -v starship >/dev/null && eval "$(starship init zsh)"

ZSH_AUTOSUGGEST_STRATEGY=completion

try_source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
	/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[arg0]='fg=15,bold'
try_source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
	/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
