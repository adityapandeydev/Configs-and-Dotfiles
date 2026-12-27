#!/bin/bash
# Toggle floating; a floating window fills the space below the bar.
BAR_HEIGHT=34

FLOATING=$(hyprctl activewindow -j | jq -r ".floating")
hyprctl dispatch "hl.dsp.window.float({ action = \"toggle\" })"

if [[ "$FLOATING" == "false" ]]; then
    read -r W H < <(hyprctl monitors -j | jq -r ".[] | select(.focused) | \"\(.width / .scale | floor) \(.height / .scale | floor)\"")
    sleep 0.05
    hyprctl dispatch "hl.dsp.window.resize({ x = $W, y = $((H - BAR_HEIGHT)) })"
    hyprctl dispatch "hl.dsp.window.move({ x = 0, y = $BAR_HEIGHT })"
fi
