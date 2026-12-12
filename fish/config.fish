fish_add_path ~/.local/bin

set -g fish_greeting ""

if status is-interactive
    # Clean abbreviations
    abbr -a c clear
    abbr -a ff fastfetch
    abbr -a .. "cd .."

    # Show minimal system summary on new terminal
    if command -q fastfetch
        fastfetch
    end
end
