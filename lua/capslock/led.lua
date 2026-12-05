local M = {}

-- sysfs attributes advertise a page-sized file even though the value is a short line.
-- Read the line, not stat.size bytes. Ignore devices unplugged between glob and open.
function M.read(glob)
  local off
  for _, path in ipairs(vim.fn.glob(glob, true, true)) do
    local file = io.open(path, "r")
    if file then
      local value = tonumber(file:read "*l" or "")
      file:close()
      if value and value ~= 0 then
        return true
      elseif value == 0 then
        off = false
      end
    end
  end
  return off -- nil means no readable brightness value, not caps lock off
end

function M.unavailable(system, ssh)
  if ssh ~= nil then
    return "SSH_CONNECTION is set; the LED belongs to the remote machine"
  elseif system ~= "Linux" then
    return "LED detection requires Linux (running " .. system .. ")"
  end
end

return M
