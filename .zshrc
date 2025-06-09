#ohmyposh
eval "$(oh-my-posh init zsh --config /opt/homebrew/opt/oh-my-posh/themes/clean-detailed.omp.json)"
#zoxide
eval "$(zoxide init zsh)"

#alias
alias cat="bat"
alias ls="eza -al --group-directories-first"
alias cd='z'


[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh