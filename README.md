# capslock.nvim

A non-focusable warning in Neovim while Caps Lock is on. The cursor stays in your buffer. Requires Neovim 0.11+ and a local Linux keyboard with a readable Caps Lock LED.

## Install

```lua
-- lazy.nvim
{
  "hosua/capslock.nvim",
  dev = true,
  event = "VeryLazy",
  cmd = "CapsLock",
  dependencies = { "hosua/opentui.nvim", "hosua/popup.nvim" },
  opts = {},
}
```

Without lazy.nvim, load the dependencies and call `require("capslock").setup()` during startup.

## Configuration

```lua
require("capslock").setup {
  enabled = true,
  text = "Caps Lock is on",
  position = "top_right", -- also "center" or "bottom_right"
  poll_ms = 200,
  led_glob = "/sys/class/leds/*::capslock/brightness",
}
```

- Any nonzero brightness value means on. Keypresses trigger a throttled check; the open warning also polls so it can close without another keypress. There is no idle poll.
- `User CapsLockOn` and `User CapsLockOff` signal detected transitions. An already-lit LED at startup fires `CapsLockOn`.
- `:CapsLock toggle` enables or disables monitoring for this session; it does not change the keyboard state. `:CapsLock status` reports the last reading or why monitoring is disabled.
- `:checkhealth capslock` explains unsupported platforms, SSH sessions, and missing or unreadable LEDs. No mappings or data files are installed.

## Development

- `make test` runs unit tests. `make integration` exercises key, event and timer lifecycles with temporary LED files.
- `make smoke` drives a real 80×24 Neovim in tmux and checks rendered text contrast for catppuccin, ashes and one_light. Set `CAPS_DEPS` to the directory containing `ui`, `base46`, `plenary.nvim`, `opentui.nvim` and `popup.nvim`. `OPENTUI_DIR` and `POPUP_DIR` can override individual checkouts.
