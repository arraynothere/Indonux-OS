# Indonux default zsh configuration
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS AUTO_CD INTERACTIVE_COMMENTS

autoload -Uz compinit && compinit
bindkey -e

# Two-line red prompt: user@host and working directory on the first line.
PROMPT=$'%F{196}┌──(%f%F{15}%n@%m%f%F{196})-[%f%F{250}%~%f%F{196}]%f\n%F{196}└─%f%F{15}%(#.#.$)%f '

command -v eza >/dev/null && alias ls='eza --group-directories-first'
alias ll='ls -lah'
command -v bat >/dev/null && alias cat='bat --paging=never'
alias update='sudo indonux-update'
alias banner='indonux-banner'

[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# System summary with the Indonux emblem in new terminals.
[[ -o login ]] || { command -v fastfetch >/dev/null && fastfetch; }
