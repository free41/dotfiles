# tmux: disable mouse reporting outside tmux (stops scrolling from printing
# escape codes after a tmux session with mouse mode exits)
if [ -z "$TMUX" ]; then
    printf '\e[?1000l'
fi
