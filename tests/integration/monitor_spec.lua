local caps = require "capslock"
local notices, events = {}, {}
package.loaded["opentui.ui"] = {
  notice = function(lines, opts)
    local notice = { lines = lines, opts = opts }
    function notice.close()
      opts.on_close "quit"
    end
    table.insert(notices, notice)
    vim.api.nvim_create_autocmd("User", { pattern = "CapsLockOff", once = true, callback = notice.close })
    return notice
  end,
}
vim.api.nvim_create_autocmd("User", {
  pattern = { "CapsLockOn", "CapsLockOff" },
  callback = function(ev)
    events[#events + 1] = ev.match
  end,
})
local function timers()
  local count = 0
  vim.uv.walk(function(h)
    if h:get_type() == "timer" and not h:is_closing() then
      count = count + 1
    end
  end)
  return count
end
local function key()
  vim.api.nvim_feedkeys("l", "nx", false)
end
vim.env.SSH_CONNECTION = nil
local dir = tmpdir()
local led = dir .. "/b"
local function setup(ms)
  caps.setup { led_glob = dir .. "/*", poll_ms = ms or 10, text = "LED warning" }
end

describe("LED monitor", function()
  it("starts idle; a key detects any nonzero LED; release needs no key", function()
    vim.fn.writefile({ "0" }, dir .. "/a")
    vim.fn.writefile({ "0" }, led)
    local before = timers()
    setup()
    eq(before, timers())
    eq(0, #notices)
    eq({}, events)
    vim.fn.writefile({ "2" }, led)
    key()
    ok(vim.wait(500, function()
      return #notices == 1
    end))
    eq("LED warning", notices[1].lines)
    local opts = notices[1].opts
    eq("warn", opts.level)
    eq("top_right", opts.position)
    eq(false, opts.focusable)
    eq(false, opts.timeout_ms)
    eq({ event = "User CapsLockOff" }, opts.dismiss_on)
    eq({ "CapsLockOn" }, events)
    vim.fn.writefile({ "0" }, led)
    ok(vim.wait(500, function()
      return #events == 2
    end))
    eq({ "CapsLockOn", "CapsLockOff" }, events)
    eq(before, timers())
  end)
  it("allocates one poll timer on startup with LED on and releases it on external close", function()
    local before = timers()
    vim.fn.writefile({ "1" }, led)
    setup(200)
    eq(before + 1, timers())
    notices[#notices].close()
    eq(before, timers())
  end)
  it("disables for a missing LED with a health reason", function()
    caps.setup { led_glob = dir .. "/missing" }
    ok(caps.status():find "LED")
    local saved, lines = vim.health, {}
    vim.health = setmetatable({}, {
      __index = function()
        return function(line)
          table.insert(lines, line)
        end
      end,
    })
    require("capslock.health").check()
    vim.health = saved
    ok(table.concat(lines, " "):find "LED")
  end)
  it("does not monitor a remote machine even if it has an LED", function()
    vim.env.SSH_CONNECTION = "fixture"
    local before = #notices
    setup()
    vim.env.SSH_CONNECTION = nil
    eq(before, #notices)
    ok(caps.status():find "SSH_CONNECTION")
  end)
  it("toggle stops and restarts detection, not the hardware LED", function()
    setup()
    vim.cmd.runtime "plugin/capslock.lua"
    vim.cmd "CapsLock toggle"
    ok(caps.status():find "disabled")
    eq({ "1" }, vim.fn.readfile(led))
    vim.cmd "CapsLock toggle"
    ok(caps.status():find "on")
    caps.setup { enabled = false, led_glob = led }
  end)
end)
