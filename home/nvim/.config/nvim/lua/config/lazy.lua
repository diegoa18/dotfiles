local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  ui = { border = "rounded" },
  change_detection = { notify = false },
})

local theme_file = vim.fn.expand("~/.local/state/dotfiles/theme/nvim.lua")
if vim.uv.fs_stat(theme_file) then
  dofile(theme_file)
end
