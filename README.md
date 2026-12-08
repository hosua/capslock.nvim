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

## Memory

- The monitor keeps one `vim.on_key` handler and, while the notice is open, one poll timer. Both are released when the notice closes, on `:CapsLock toggle` and on a new `setup()`. 40 on/off cycles leave no timer, autocommand or handle behind (`tests/integration/monitor_spec.lua`).
- Measured with `memprobe` (3 runs x 5 iterations, whole process tree) in a bare `nvim --clean` with this plugin, opentui.nvim and popup.nvim: +2.2M after the scenario (dozens of notice cycles, typing sessions, `:CapsLock toggle`, three positions).
- In a full config the same run shows about +14M after close, and the same typing without this plugin shows +14M too: insert-mode plugins loading on first use, not capslock.nvim.

## Development

- `make test` runs unit tests. `make integration` exercises key, event and timer lifecycles with temporary LED files.
- `make smoke` drives a real 80×24 Neovim in tmux and checks rendered text contrast for catppuccin, ashes and one_light. Set `CAPS_DEPS` to the directory containing `ui`, `base46`, `plenary.nvim`, `opentui.nvim` and `popup.nvim`. `OPENTUI_DIR` and `POPUP_DIR` can override individual checkouts.
