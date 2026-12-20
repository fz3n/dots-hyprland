# Commands to run in interactive sessions can go here
if status is-interactive
    # No greeting
    set fish_greeting

    # Use starship
    function starship_transient_prompt_func
        /usr/bin/starship module character
    end
    if test "$TERM" != "linux"
        /usr/bin/starship init fish | source
        enable_transience
    end
    
    # Colors
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        /usr/bin/cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan /usr/bin/pacman
    alias q '/usr/bin/qs -c ii'
    if test "$TERM" != "linux"
        alias ls '/usr/bin/eza --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh '/usr/bin/kitten ssh'
    end
end
