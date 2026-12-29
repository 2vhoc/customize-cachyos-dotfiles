# FZF integration with unified Cool Graphite / Nord palette
if type -q fd
    set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
    set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
end

if type -q bat
    set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
end

if type -q eza
    set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always {}'"
end

set -gx FZF_DEFAULT_OPTS '--height=55% --layout=reverse --border=rounded --margin=1 --padding=1 --color=bg+:#2a323d,bg:#121417,spinner:#88a4bc,hl:#88c0d0,fg:#dce2ea,header:#7a8594,info:#8fbcbb,pointer:#88a4bc,marker:#a3be8c,fg+:#eef2f7,prompt:#88a4bc,hl+:#88c0d0,border:#2f3844'
