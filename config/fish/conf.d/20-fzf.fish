# FZF configuration
set -x FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
set -x FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
