-- Defines :CapsLock at startup without loading the plugin's Lua modules.
-- Everything heavy is required inside the callbacks, so a lazy.nvim
-- `cmd = { "CapsLock" }` stub and this file agree on the same entry point.
if vim.g.loaded_capslock then
  return
end
vim.g.loaded_capslock = true

vim.api.nvim_create_user_command("CapsLock", function(args)
  require("capslock.commands").dispatch(args.fargs, args.bang)
end, {
  nargs = "*",
  bang = true,
  desc = "capslock",
  complete = function(arglead, cmdline, pos)
    return require("capslock.commands").complete(arglead, cmdline, pos)
  end,
})
