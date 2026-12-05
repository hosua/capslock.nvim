#!/usr/bin/env bash
# Read the actual warning cells from an isolated terminal, not just the float's buffer.
set -euo pipefail
cd "$(dirname "$0")/../.."
export CAPS_DEPS=${CAPS_DEPS:-$HOME/dev/hosua/nvim/submodules}
core=${OPENTUI_DIR:-$CAPS_DEPS/opentui.nvim}
# shellcheck source=/dev/null
source "$core/tests/smoke/lib.sh"
root=$(mktemp -d)
export CAPS_LED=$root/brightness XDG_DATA_HOME=$root/data XDG_CACHE_HOME=$root/cache XDG_CONFIG_HOME=$root/config XDG_STATE_HOME=$root/state
unset SSH_CONNECTION
for CAPS_THEME in catppuccin ashes one_light; do
    export CAPS_THEME
    echo 0 > "$CAPS_LED"
    smoke_start 80 24 nvim --clean -u tests/smoke/init.lua --listen "$root/nvim"
    trap 'smoke_stop; rm -rf -- "$root"' EXIT
    smoke_reject 'Caps Lock is on'
    echo 1 > "$CAPS_LED"
    smoke_keys l
    nvim --server "$root/nvim" --remote-expr 'wait(2000, {-> len(nvim_list_wins()) == 2})' | grep -Fx 0
    smoke_expect 'Caps Lock is on'
    bg=$(nvim --server "$root/nvim" --remote-expr "luaeval('require(\"opentui.theme\").resolve().tokens.bg')")
    rgb=$(printf '%d,%d,%d' "0x${bg:1:2}" "0x${bg:3:2}" "0x${bg:5:2}")
    tmux -L "$SMOKE_SOCK" capture-pane -p -e | python3 -I "$core/tests/live/cells.py" "$rgb" > "$root/contrast" || { cat "$root/contrast"; smoke_screen; exit 1; }
    # cells.py reports 99 / None when no coloured body was found: that is not a pass.
    grep -E '^body:.* at \(' "$root/contrast" | sed "s/^/$CAPS_THEME /"
    echo 0 > "$CAPS_LED"
    nvim --server "$root/nvim" --remote-expr 'wait(2000, {-> winnr("$") == 1 && len(nvim_list_wins()) == 1})' | grep -Fx 0
    smoke_reject 'Caps Lock is on|E[0-9]+:'
    smoke_stop
done
rm -rf -- "$root"
