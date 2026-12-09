vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Desactivar Netrw para que no intercepte `nvim .`
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.keymaps")
require("config.lazy")
