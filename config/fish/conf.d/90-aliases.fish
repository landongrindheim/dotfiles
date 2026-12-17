# Navigation aliases
alias .. "cd .."
alias ... "cd ../.."
alias .... "cd ../../.."

# File listing
alias ll 'ls -alhG'
alias vi vim
alias dotfiles 'cd ~/dotfiles'

# Git aliases and functions
function g
    if test (count $argv) -gt 0
        git $argv
    else
        git status
    end
end
complete -c g -w git

function gg
    if not git rev-parse --is-inside-working-tree >/dev/null 2>&1
        if command -v ag >/dev/null 2>&1
            ag $argv
        else
            grep -r $argv .
        end
    else
        git grep $argv
    end
end

