# Hermetic: fake LED file, never the real keyboard. Run from the repo root with
# CAPS_DEPS (base46/ui/plenary.nvim/opentui.nvim/popup.nvim parent), optional OPENTUI_DIR/POPUP_DIR.
Output docs/media/notice.gif
Set Shell bash
Set Width 1000
Set Height 400
Set FontSize 16
Hide
Type "export CAPS_THEME=catppuccin CAPS_LED=$(mktemp -d)/led XDG_DATA_HOME=$(mktemp -d) XDG_CACHE_HOME=$(mktemp -d) XDG_STATE_HOME=$(mktemp -d); unset SSH_CONNECTION; echo 0 > $CAPS_LED; printf 'one\ntwo\nthree\n' > /tmp/capslock-demo.txt; clear" Enter
Type "nvim --clean -u tests/smoke/init.lua /tmp/capslock-demo.txt" Enter
Sleep 2s
Show
Type "j"
Sleep 1s
Type ":call writefile(['1'], $CAPS_LED)" Enter
Type "jk"
Sleep 1500ms
Screenshot docs/media/notice.png
Type ":call writefile(['0'], $CAPS_LED)" Enter
Sleep 1s
Screenshot docs/media/notice-off.png
Sleep 500ms
