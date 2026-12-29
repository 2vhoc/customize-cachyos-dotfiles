# Default editor
if type -q micro
    set -gx EDITOR micro
    set -gx VISUAL micro
end

# Abbreviations (interactive only)
if status is-interactive
    # Git
    abbr -a g 'git'
    abbr -a gs 'git status -sb'
    abbr -a ga 'git add'
    abbr -a gaa 'git add -A'
    abbr -a gc 'git commit -m'
    abbr -a gp 'git push'
    abbr -a gl 'git pull'
    abbr -a gd 'git diff'
    abbr -a gds 'git diff --staged'
    abbr -a glo 'git log --oneline --graph --decorate -n 20'
    abbr -a gco 'git checkout'
    abbr -a gsw 'git switch'
    abbr -a gb 'git branch -vv'

    # General utilities
    abbr -a c 'clear'
    abbr -a b 'bat'
    abbr -a nf 'fastfetch'
    abbr -a df 'duf'
    abbr -a top 'btop'
    abbr -a pac 'sudo pacman -S'
    abbr -a pacr 'sudo pacman -Rns'
    abbr -a pacs 'pacman -Ss'
end

# Create directory and cd into it
function mkcd --description 'Create directory and enter it'
    if test (count $argv) -lt 1
        echo "Usage: mkcd <dir>"
        return 1
    end
    mkdir -p "$argv[1]"; and cd "$argv[1]"
end

# Fuzzy find file with preview and open in $EDITOR
function ff --description 'Fuzzy find file and open in editor'
    set -l file (fd --type f --hidden --follow --exclude .git | fzf --preview 'bat --color=always --style=numbers --line-range=:200 {}')
    if test -n "$file"
        eval $EDITOR (string escape -- "$file")
    end
end

# Live ripgrep + fzf search with bat line highlight
function fgrep --description 'Search text with ripgrep + fzf and open at line'
    set -l query (string join ' ' $argv)
    set -l match (rg --line-number --no-heading --color=always --smart-case -- "$query" 2>/dev/null | fzf --ansi --delimiter : \
        --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
        --preview-window '+{2}-/2')
    if test -n "$match"
        set -l parts (string split -m 2 ':' -- "$match")
        set -l file "$parts[1]"
        set -l line "$parts[2]"
        if test "$EDITOR" = micro
            micro "$file:$line"
        else if test "$EDITOR" = vim -o "$EDITOR" = nvim
            $EDITOR "+$line" "$file"
        else
            eval $EDITOR (string escape -- "$file")
        end
    end
end

# Fuzzy kill running process
function fkill --description 'Fuzzy select and kill process'
    set -l pids (ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | sed 1d | fzf -m --header='TAB to multi-select, ENTER to kill -9' | awk '{print $1}')
    if test -n "$pids"
        echo $pids | xargs kill -9
    end
end

# Clean listening ports view
function ports --description 'Show listening TCP/UDP ports'
    ss -tulpn
end

# Universal archive extractor
function extract --description 'Extract common archive formats'
    if test (count $argv) -lt 1
        echo "Usage: extract <archive>"
        return 1
    end
    set -l file "$argv[1]"
    if not test -f "$file"
        echo "File not found: $file"
        return 1
    end
    switch "$file"
        case '*.tar.gz' '*.tgz'
            tar -xzf "$file"
        case '*.tar.zst'
            tar --zstd -xf "$file"
        case '*.tar.xz' '*.txz'
            tar -xJf "$file"
        case '*.tar.bz2' '*.tbz2'
            tar -xjf "$file"
        case '*.tar'
            tar -xf "$file"
        case '*.zip'
            unzip "$file"
        case '*.7z'
            7z x "$file"
        case '*.gz'
            gunzip "$file"
        case '*.bz2'
            bunzip2 "$file"
        case '*'
            echo "Unsupported archive format: $file"
            return 1
    end
end

# Crisp 1-screen system summary
function sysinfo --description 'Compact system status summary'
    set_color e2e8f0
    echo (hostname) "·" (uname -sr)
    set_color 94a3b8
    echo "Uptime: "(uptime -p | string replace 'up ' '')
    set_color normal
    echo ""
    free -h
    echo ""
    if type -q duf
        duf -only local
    else
        df -h
    end
end
