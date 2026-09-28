function __tat_sessions
    set -l sessions (tmux list-sessions -F '#S' 2>/dev/null)
    if set -q TMUX
        set -l current (tmux display-message -p '#S')
        set sessions (string match -v -- $current $sessions)
    end
    printf '%s\n' $sessions
end

complete -c tat -f -a '(__tat_sessions)'
