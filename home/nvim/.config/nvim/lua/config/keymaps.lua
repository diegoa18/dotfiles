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

-- Save and quit
map({ "n", "v" }, "<C-s>", "<cmd>w<cr>", { desc = "Save file" })
map("i", "<C-s>", "<C-o><cmd>w<cr>", { desc = "Save file" })
cmd_all("<C-q>", close_file_or_quit, "Close current file without saving (or quit if last)")
cmd_all("<C-w>", close_file_or_quit, "Close current file without saving")

-- Zed-style search and navigation
cmd_all("<C-p>", function() require("snacks").picker.files() end, "Find files in project")
cmd_all("<C-S-f>", function() require("snacks").picker.grep() end, "Search text in project")
cmd_all("<C-f>", function() require("snacks").picker.lines() end, "Search in current file")
cmd_all("<C-S-e>", "Neotree toggle right", "Toggle file explorer")

-- Standard editing
map("n", "<C-z>", "u", { desc = "Undo" })
map("i", "<C-z>", "<C-o>u", { desc = "Undo" })
map("n", "<C-S-z>", "<C-r>", { desc = "Redo" })
map("i", "<C-S-z>", "<C-o><C-r>", { desc = "Redo" })
map("n", "<C-y>", "<C-r>", { desc = "Redo" })
map("i", "<C-y>", "<C-o><C-r>", { desc = "Redo" })

map("n", "<C-a>", "ggVG", { desc = "Select all" })
map("i", "<C-a>", "<Esc>ggVG", { desc = "Select all" })

map("v", "<C-c>", '"+y', { desc = "Copy selection" })
map("v", "<C-x>", '"+d', { desc = "Cut selection" })
map("n", "<C-v>", '"+p', { desc = "Paste" })
map("i", "<C-v>", "<C-r>+", { desc = "Paste" })
map("v", "<C-v>", '"+p', { desc = "Paste" })

-- Toggle comments with Ctrl+/
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle line comment" })
map("v", "<C-/>", "gc", { remap = true, desc = "Toggle selection comment" })
map("i", "<C-/>", "<C-o>gcc", { remap = true, desc = "Toggle line comment" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Toggle line comment" })
map("v", "<C-_>", "gc", { remap = true, desc = "Toggle selection comment" })
map("i", "<C-_>", "<C-o>gcc", { remap = true, desc = "Toggle line comment" })

-- Move lines with Alt+Arrows
map("n", "<A-Down>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-Up>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<A-Down>", "<Esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-Up>", "<Esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("v", "<A-Down>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-Up>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Window navigation
map("n", "<C-Left>", "<C-w>h", { desc = "Left window" })
map("n", "<C-Right>", "<C-w>l", { desc = "Right window" })
map("n", "<C-h>", "<C-w>h", { desc = "Left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Right window" })

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Floating terminal and LazyGit
cmd_all("<C-t>", function() require("snacks").terminal.toggle() end, "Toggle floating terminal")
map("t", "<C-t>", function() require("snacks").terminal.toggle() end, { desc = "Hide floating terminal" })
map("n", "<leader>gg", function() require("snacks").lazygit() end, { desc = "Open LazyGit" })
