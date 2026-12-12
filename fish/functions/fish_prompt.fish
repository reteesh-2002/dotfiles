function fish_prompt
    set -l last_status $status

    # Git prompt settings (built-in Fish, zero bloat)
    set -g __fish_git_prompt_showdirtystate 1
    set -g __fish_git_prompt_showuntrackedfiles 1
    set -g __fish_git_prompt_color_branch magenta
    set -g __fish_git_prompt_color_dirtystate yellow
    set -g __fish_git_prompt_char_dirtystate "*"
    set -g __fish_git_prompt_char_untrackedfiles "?"

    echo ""
    set_color --bold cyan
    echo -n (prompt_pwd)
    set_color normal

    fish_git_prompt " (%s)"

    echo ""
    if test $last_status -eq 0
        set_color --bold green
    else
        set_color --bold red
    end
    echo -n "❯ "
    set_color normal
end
