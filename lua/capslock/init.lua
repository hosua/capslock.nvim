local led = require "capslock.led"
local config = require "capslock.config"
local M = {}
local key_ns = vim.api.nvim_create_namespace "capslock.monitor"
local throttle_ms = 50
local current

local function close_timer(timer)
  if timer and not timer:is_closing() then
    timer:stop()
    timer:close()
  end
end

local function stop(s, reason)
  s.reason = reason
  vim.on_key(nil, key_ns)
  close_timer(s.trailing)
  close_timer(s.poll)
  if s.notice then
    s.notice:close()
  end
end

local function sample(s)
  if current ~= s or s.reason then
    return
  end
  s.last = vim.uv.now()
  local on = led.read(s.cfg.led_glob)
  if on == nil then
    stop(s, "no readable Caps Lock LED matches " .. s.cfg.led_glob)
    return
  end
  local changed = on ~= s.on
  s.on = on
  if on and not s.notice then
    s.notice = require("opentui.ui").notice(s.cfg.text, {
      level = "warn",
      position = s.cfg.position,
      timeout_ms = false,
      dismiss_on = { event = "User CapsLockOff" },
      focusable = false,
      on_close = function()
        close_timer(s.poll)
        s.poll, s.notice = nil, nil
      end,
    })
    local timer = assert(vim.uv.new_timer())
    s.poll = timer
    timer:start(
      s.cfg.poll_ms,
      s.cfg.poll_ms,
      vim.schedule_wrap(function()
        if s.poll == timer then
          sample(s)
        end
      end)
    )
  end
  if changed then
    vim.api.nvim_exec_autocmds("User", { pattern = on and "CapsLockOn" or "CapsLockOff" })
  end
end

local function key(s)
  -- Coalesce a burst, including its last key: don't miss a change just because the
  -- typist stopped during the throttle interval. Never open a float under textlock.
  if s.pending then
    return
  end
  s.pending = true
  local function check()
    s.pending, s.trailing = false, nil
    sample(s)
  end
  local delay = throttle_ms - (vim.uv.now() - s.last)
  if delay > 0 then
    s.trailing = vim.defer_fn(check, delay)
  else
    vim.schedule(check)
  end
end

function M.setup(opts)
  local cfg = config.resolve(opts)
  if current then
    stop(current, "reconfigured")
  end
  local s = { cfg = cfg, on = false }
  current = s
  if not cfg.enabled then
    s.reason = "turned off in configuration"
    return
  end
  s.reason = led.unavailable(vim.uv.os_uname().sysname, vim.env.SSH_CONNECTION)
  if s.reason then
    return
  end
  sample(s)
  if current == s and not s.reason then
    vim.on_key(function()
      key(s)
    end, key_ns)
  end
end

function M.status()
  if not current then
    return "monitor not configured"
  end
  if current.reason then
    return "monitor disabled: " .. current.reason
  end
  return "Caps Lock is " .. (current.on and "on" or "off")
end

function M.toggle()
  local cfg = vim.deepcopy(config.get())
  cfg.enabled = current == nil or not current.cfg.enabled
  M.setup(cfg)
end

return M
