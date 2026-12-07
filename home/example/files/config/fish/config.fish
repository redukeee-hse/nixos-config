# Interactive shell in kitty. Autosuggestions, syntax highlighting and
# completions come with fish itself; the login shell and all scripts stay bash.
status is-interactive; or exit

set -g fish_greeting

# Same guards as .bashrc: rm asks once before removing more than three files
# or recursing; cp and mv ask before overwriting; `del` moves to the trash.
alias rm 'rm -I --preserve-root=all'
alias cp 'cp -i'
alias mv 'mv -i'
alias del 'trash-put'

# Modern replacements, same habits.
alias ls 'eza --icons=auto --group-directories-first'
alias ll 'eza -l --icons=auto --git --group-directories-first'
alias la 'eza -la --icons=auto --git --group-directories-first'
alias tree 'eza --tree --icons=auto'
alias cat 'bat --paging=never --style=plain'
alias lg 'lazygit'

# VS Code terminals follow the editor theme; others get the pywal palette.
if test "$TERM_PROGRAM" = vscode
    printf '\e]104\a\e]110\a\e]111\a\e]112\a'
else if test -r ~/.cache/wal/sequences; and set -q WAYLAND_DISPLAY
    command cat ~/.cache/wal/sequences
end

# Syntax colours by role, from the pywal palette. fish's defaults name ANSI
# slots (red for errors, blue for commands...), but pywal fills those slots
# by brightness, not hue: on a red wallpaper "red" can be dark blue. So the
# command takes the desktop accent (color4, as Waybar and the rest), the
# text the foreground, and suggestions a neutral grey between the two.
function __wal_mix --description 'mix two hex colours: a b t (0 = a, 1 = b)'
    set -l out
    for i in 1 3 5
        set -l x (math 0x(string sub -s $i -l 2 $argv[1]))
        set -l y (math 0x(string sub -s $i -l 2 $argv[2]))
        set -a out (printf '%02x' (math -s0 "$x + ($y - $x) * $argv[3]"))
    end
    string join '' $out
end

function __wal_apply_colors --on-event fish_prompt
    test "$TERM_PROGRAM" != vscode; or return
    # Fast path on every prompt: skip recomputing if the palette has not changed.
    if set -q __wal_applied_rev; and test "$__wal_applied_rev" = "$__wal_palette_rev"
        return
    end

    # Primary roles use ANSI slots so already-open idle terminals repaint
    # immediately when wal-color-export.sh writes ~/.cache/wal/sequences:
    # `normal` is Kitty's foreground, `blue` is color4 (the desktop accent).
    set -g fish_color_normal normal
    set -g fish_color_command blue
    set -g fish_color_keyword blue
    set -g fish_color_param normal
    set -g fish_color_error blue --underline
    set -g fish_color_valid_path --underline
    set -g fish_pager_color_prefix blue
    set -g fish_pager_color_completion normal

    set -l bg ''
    set -l fg ''
    set -l accent ''
    # Prefer colors-kitty.conf: apply-palette.sh keeps it dark-themed even in
    # light mode so translucent terminals stay readable.
    if test -r ~/.cache/wal/colors-kitty.conf
        while read -l key val
            switch $key
                case background
                    set bg (string trim -- (string replace '#' '' -- $val))
                case foreground
                    set fg (string trim -- (string replace '#' '' -- $val))
                case color4
                    set accent (string trim -- (string replace '#' '' -- $val))
            end
        end < ~/.cache/wal/colors-kitty.conf
    else if test -r ~/.cache/wal/colors
        set -l pal (string replace '#' '' < ~/.cache/wal/colors)
        set bg $pal[1]
        set fg $pal[8]
        set accent $pal[5]
    end
    test -n "$bg" -a -n "$fg" -a -n "$accent"; or return

    set -l soft (__wal_mix $accent $fg 0.45)
    set -l muted (__wal_mix $fg $bg 0.55)

    set -g fish_color_option $soft
    set -g fish_color_quote $soft
    set -g fish_color_escape $soft
    set -g fish_color_redirection $soft
    set -g fish_color_operator $soft
    set -g fish_color_end $soft
    set -g fish_color_autosuggestion $muted
    set -g fish_color_comment $muted
    set -g fish_color_selection --background=(__wal_mix $bg $accent 0.35)
    set -g fish_color_search_match --background=(__wal_mix $bg $accent 0.35)
    set -g fish_pager_color_description $muted
    set -g fish_pager_color_progress $muted
    set -g __wal_applied_rev "$__wal_palette_rev"
end
__wal_apply_colors

# `y` opens yazi and cds into the folder it was left in.
function y
    set tmp (mktemp -t yazi-cwd.XXXXXX)
    yazi $argv --cwd-file="$tmp"
    if read -z cwd < "$tmp"; and test -n "$cwd"; and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end

zoxide init fish --cmd cd | source
fzf --fish | source
starship init fish | source
