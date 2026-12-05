#!/usr/bin/env bash
# Check the real config's lazy trigger without ever consulting the host keyboard.
set -euo pipefail
# shellcheck disable=SC2034
LIVE_ISOLATE='base46 sessions formatter-picker telescope_history nvnotify1'
# shellcheck source=/dev/null
source "${NVIM_CONFIG_REPO:-$HOME/.config/nvim}/scripts/live_lib.sh"
live_setup
trap live_teardown EXIT
live_config_from_repo
cp -r "$LIVE_REAL_DATA/base46" "$LIVE_TMP/data/nvim/base46"
export XDG_CACHE_HOME="$LIVE_TMP/cache" CAPS_LED="$LIVE_PROJ/brightness"
printf '1\n' > "$CAPS_LED"
live_nvim 100 32 --listen "$LIVE_TMP/server" --cmd 'lua vim.env.SSH_CONNECTION = "fixture"' "$LIVE_PROJ/notes.txt"
trap live_teardown EXIT
rx() { nvim --server "$LIVE_TMP/server" --remote-expr "$1"; }
# Check package.loaded first: requiring capslock here would mask a broken load trigger.
rx "wait(5000, {-> luaeval('package.loaded.capslock ~= nil')})" | grep -Fx 0
rx "execute('CapsLock status')" | grep -F SSH_CONNECTION
rx "luaeval('(function() vim.env.SSH_CONNECTION=nil; require(\"capslock\").setup {led_glob=vim.env.CAPS_LED}; return true end)()')" >/dev/null
smoke_expect 'Caps Lock is on'
printf '0\n' > "$CAPS_LED"
rx "wait(2000, {-> luaeval('require(\"capslock\").status()') ==# 'Caps Lock is off'})" | grep -Fx 0
smoke_reject 'Caps Lock is on'
