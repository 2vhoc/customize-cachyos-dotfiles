source /usr/share/cachyos-fish-config/cachyos-config.fish

# Disable startup greeting (type 'nf' for fastfetch anytime)
function fish_greeting
end

# Enable fzf shell keybindings (Ctrl+R, Ctrl+T, Alt+C)
if status is-interactive; and type -q fzf
    fzf --fish | source
end

# Cool Graphite / Nord 2-line bracket prompt
function fish_prompt
    set -l last_status $status
    set -g __workstation_last_status $last_status

    # Line 1: ┌─ user at host in ~/path on branch ✓ 26-12-29 · 15:52:01
    set_color 7a8594
    echo -n '┌─ '
    set_color 8fbcbb
    echo -n (whoami)
    set_color 7a8594
    echo -n ' at '
    set_color 88a4bc
    echo -n (prompt_hostname)
    set_color 7a8594
    echo -n ' in '
    set_color 88c0d0
    echo -n (prompt_pwd --full-length-dirs=2)

    # Optional Python venv indicator
    if set -q VIRTUAL_ENV
        set_color a899b8
        echo -n ' ('(basename "$VIRTUAL_ENV")')'
    end

    # Git branch + clean/dirty indicator
    set -l git_branch (command git symbolic-ref --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
    if test -n "$git_branch"
        set_color 7a8594
        echo -n ' on '
        set_color a899b8
        echo -n "$git_branch"
        set -l git_status (command git status --porcelain 2>/dev/null)
        if test -z "$git_status"
            set_color a3be8c
            echo -n ' ✓'
        else
            set_color bf616a
            echo -n ' *'
        end
    end

    set_color 7a8594
    echo -n ' '(date '+%y-%m-%d · %H:%M:%S')
    set_color normal
    echo ''

    # Line 2: └─ ❯
    set_color 7a8594
    echo -n '└─ '
    if test $last_status -eq 0
        set_color 88a4bc
    else
        set_color bf616a
    end
    echo -n '❯ '
    set_color normal
end

# Right prompt: only error badge and slow command duration (>= 1.5s)
function fish_right_prompt
    if set -q __workstation_last_status; and test $__workstation_last_status -ne 0
        set_color bf616a
        echo -n "✗ $__workstation_last_status "
        set_color normal
    end

    if set -q CMD_DURATION; and test $CMD_DURATION -ge 1500
        set -l secs (math -s1 "$CMD_DURATION / 1000")
        set_color 7a8594
        echo -n "$secs"s
        set_color normal
    end
end
