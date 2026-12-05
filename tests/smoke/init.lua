local deps = assert(vim.env.CAPS_DEPS)
for _, repo in ipairs { "ui", "base46", "plenary.nvim" } do
  vim.opt.rtp:prepend(deps .. "/" .. repo)
end
vim.opt.rtp:prepend(vim.env.OPENTUI_DIR or deps .. "/opentui.nvim")
vim.opt.rtp:prepend(vim.env.POPUP_DIR or deps .. "/popup.nvim")
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.opt.shortmess:append "I"
vim.o.termguicolors = true
vim.g.base46_cache = vim.fn.stdpath "cache" .. "/base46/"
require("nvconfig").base46.theme = assert(vim.env.CAPS_THEME)
-- Only load the integrations the float uses; no NvChad startup or user caches.
local base = require "base46"
vim.o.background = base.get_theme_tb "type"
for _, name in ipairs { "defaults", "syntax", "lsp" } do
  for group, spec in pairs(base.get_integration(name)) do
    vim.api.nvim_set_hl(0, group, spec)
  end
end
require("capslock").setup { led_glob = assert(vim.env.CAPS_LED) }
