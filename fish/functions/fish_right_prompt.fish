function fish_right_prompt
    if test $CMD_DURATION -gt 2000
        set -l secs (math -s1 "$CMD_DURATION / 1000")
        set_color yellow
        echo -n "{$secs}s "
    end
    set_color brblack
    echo -n (date "+%H:%M")
    set_color normal
end
