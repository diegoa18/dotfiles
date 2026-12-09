local map = vim.keymap.set

local function cmd_all(lhs, fn, desc)
  local action = type(fn) == "function" and fn or function() vim.cmd(fn) end
  map({ "n", "v" }, lhs, action, { desc = desc })
  map("i", lhs, function()
    vim.cmd("stopinsert")
    action()
  end, { desc = desc })
end

local function close_file_or_quit()
  local bufs = vim.fn.getbufinfo({ buflisted = 1 })
  if #bufs > 1 then
    vim.cmd("bdelete!")
  else
    vim.cmd("qa!")
  end
end

-- Guardar y salir
map({ "n", "v" }, "<C-s>", "<cmd>w<cr>", { desc = "Guardar archivo" })
map("i", "<C-s>", "<C-o><cmd>w<cr>", { desc = "Guardar archivo" })
cmd_all("<C-q>", close_file_or_quit, "Cerrar archivo actual sin guardar (o salir si es el último)")
cmd_all("<C-w>", close_file_or_quit, "Cerrar archivo actual sin guardar")

-- Búsqueda y navegación estilo Zed
cmd_all("<C-p>", function() require("snacks").picker.files() end, "Buscar archivos en proyecto")
cmd_all("<C-S-f>", function() require("snacks").picker.grep() end, "Buscar texto en proyecto")
cmd_all("<C-f>", function() require("snacks").picker.lines() end, "Buscar en archivo actual")
cmd_all("<C-S-e>", "Neotree toggle right", "Abrir/cerrar árbol de archivos")

-- Edición estándar
map("n", "<C-z>", "u", { desc = "Deshacer" })
map("i", "<C-z>", "<C-o>u", { desc = "Deshacer" })
map("n", "<C-S-z>", "<C-r>", { desc = "Rehacer" })
map("i", "<C-S-z>", "<C-o><C-r>", { desc = "Rehacer" })
map("n", "<C-y>", "<C-r>", { desc = "Rehacer" })
map("i", "<C-y>", "<C-o><C-r>", { desc = "Rehacer" })

map("n", "<C-a>", "ggVG", { desc = "Seleccionar todo" })
map("i", "<C-a>", "<Esc>ggVG", { desc = "Seleccionar todo" })

map("v", "<C-c>", '"+y', { desc = "Copiar selección" })
map("v", "<C-x>", '"+d', { desc = "Cortar selección" })
map("n", "<C-v>", '"+p', { desc = "Pegar" })
map("i", "<C-v>", "<C-r>+", { desc = "Pegar" })
map("v", "<C-v>", '"+p', { desc = "Pegar" })

-- Comentar líneas con Ctrl+/
map("n", "<C-/>", "gcc", { remap = true, desc = "Comentar línea" })
map("v", "<C-/>", "gc", { remap = true, desc = "Comentar selección" })
map("i", "<C-/>", "<C-o>gcc", { remap = true, desc = "Comentar línea" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Comentar línea" })
map("v", "<C-_>", "gc", { remap = true, desc = "Comentar selección" })
map("i", "<C-_>", "<C-o>gcc", { remap = true, desc = "Comentar línea" })

-- Mover líneas con Alt+Flechas
map("n", "<A-Down>", "<cmd>m .+1<cr>==", { desc = "Mover línea abajo" })
map("n", "<A-Up>", "<cmd>m .-2<cr>==", { desc = "Mover línea arriba" })
map("i", "<A-Down>", "<Esc><cmd>m .+1<cr>==gi", { desc = "Mover línea abajo" })
map("i", "<A-Up>", "<Esc><cmd>m .-2<cr>==gi", { desc = "Mover línea arriba" })
map("v", "<A-Down>", ":m '>+1<cr>gv=gv", { desc = "Mover selección abajo" })
map("v", "<A-Up>", ":m '<-2<cr>gv=gv", { desc = "Mover selección arriba" })

-- Navegación entre paneles
map("n", "<C-Left>", "<C-w>h", { desc = "Panel izquierdo" })
map("n", "<C-Right>", "<C-w>l", { desc = "Panel derecho" })
map("n", "<C-h>", "<C-w>h", { desc = "Panel izquierdo" })
map("n", "<C-j>", "<C-w>j", { desc = "Panel inferior" })
map("n", "<C-k>", "<C-w>k", { desc = "Panel superior" })
map("n", "<C-l>", "<C-w>l", { desc = "Panel derecho" })

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Limpiar búsqueda" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Terminal flotante y LazyGit (estilo Zed / Neovim)
cmd_all("<C-t>", function() require("snacks").terminal.toggle() end, "Abrir/ocultar terminal flotante")
map("t", "<C-t>", function() require("snacks").terminal.toggle() end, { desc = "Ocultar terminal flotante" })
map("n", "<leader>gg", function() require("snacks").lazygit() end, { desc = "Abrir LazyGit" })
