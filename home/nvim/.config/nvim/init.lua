pcall(vim.cmd, "language messages en_US.UTF-8")

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable Netrw so it does not intercept `nvim .`
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.keymaps")
require("config.lazy")
