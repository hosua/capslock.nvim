local led = require "capslock.led"
describe("platform support", function()
  for _, system in ipairs { "Darwin", "Windows_NT" } do
    it("explains why " .. system .. " is unsupported", function()
      ok(led.unavailable(system, nil):find(system))
    end)
  end
  it("allows local Linux only", function()
    eq(nil, led.unavailable("Linux", nil))
    ok(led.unavailable("Linux", ""):find "SSH_CONNECTION")
  end)
end)
