starship init fish | source

set -gx fish_greeting

fish_hybrid_key_bindings

bind -M insert \cn down-or-search
bind -M insert \cp up-or-search

abbr -a j 'joshuto'
abbr -a mp 'python manage.py'
abbr -a ll 'lsd -la'
abbr -a ap 'source .venv/bin/activate.fish'
abbr -a dp 'deactivate'
abbr -a cdd 'cd ~/dev'
abbr -a cdb 'cd ~/dev/birthdaybot'
abbr -a cdc 'cd ~/dev/dotfiles'
abbr -a cdk 'cd ~/dev/kardice'
abbr -a cdm 'cd ~/mmm'
abbr -a cds 'cd ~/.ssh'

if not set -q SSH_AUTH_SOCK
    ssh-agent -c | source
end

direnv hook fish | source

fish_add_path ~/.cargo/bin