starship init fish | source

set -gx fish_greeting

if not set -q EDITOR
    set -gx EDITOR vim
end

fish_hybrid_key_bindings

bind -M insert \cn down-or-search
bind -M insert \cp up-or-search

abbr -a mp 'python manage.py'
abbr -a ll 'lsd -la'
abbr -a cdbirthdaybot 'cd ~/dev/birthdaybot'
abbr -a cdbirthdaybot_slack_free 'cd ~/dev/birthdaybot_slack_free'
abbr -a cdtimebot 'cd ~/dev/timebot'
abbr -a cddotfiles 'cd ~/dev/dotfiles'
abbr -a cdkardice 'cd ~/dev/kardice'
abbr -a cdssh 'cd ~/.ssh'

if not set -q SSH_AUTH_SOCK
    ssh-agent -c | source
end

fish_add_path ~/.cargo/bin
fish_add_path ~/.local/bin

mise activate fish | source
