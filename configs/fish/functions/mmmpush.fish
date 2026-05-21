function mmmpush
    set -l here (pwd)
    begin
        cd ~/mmm/
        git add .
        git commit -m (string join ' ' -- $argv)
        git push
        cd $here
    end &
end