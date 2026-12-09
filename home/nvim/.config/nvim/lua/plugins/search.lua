return {
  {
    "folke/snacks.nvim",
    priority = 900,
    lazy = false,
    opts = {
      dashboard = {
        enabled = true,
        preset = {
          header = [[
 _   _ _____ _____     _____ __  __
| \ | | ____/ _ \ \   / /_ _|  \/  |
|  \| |  _|| | | \ \ / / | || |\/| |
| |\  | |__| |_| |\ V /  | || |  | |
|_| \_|_____\___/  \_/  |___|_|  |_|
]],
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
      notifier = {
        enabled = true,
        timeout = 3000,
        style = "compact",
      },
      terminal = {
        enabled = true,
        win = {
          style = "float",
          border = "rounded",
          width = 0.85,
          height = 0.80,
          wo = { winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder" },
        },
      },
      lazygit = {
        enabled = true,
        win = {
          border = "rounded",
          wo = { winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder" },
        },
      },
      image = {
        enabled = true,
        doc = {
          enabled = true,
          inline = true,
          float = true,
        },
      },
      picker = {
        enabled = true,
        layout = {
          preset = "default",
          layout = {
            width = 0.85,
            height = 0.82,
          },
        },
        sources = {
          lines = {
            layout = {
              preset = "vscode",
              preview = false,
              layout = {
                backdrop = false,
                row = 1,
                width = 0.55,
                min_width = 60,
                height = 0.35,
                border = "rounded",
              },
            },
          },
        },
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } },
            },
          },
        },
      },
    },
    config = function(_, opts)
      require("snacks").setup(opts)
      local function set_picker_hl()
        local pal = require("catppuccin.palettes").get_palette()
        local bg = "none"
        for _, group in ipairs({
          "SnacksPicker", "SnacksPickerNormal", "SnacksPickerInput",
          "SnacksPickerList", "SnacksPickerPreview",
          "SnacksNotifierInfo", "SnacksNotifierWarn", "SnacksNotifierError", "SnacksNotifierDebug",
        }) do
          vim.api.nvim_set_hl(0, group, { bg = bg })
        end
        for _, group in ipairs({
          "SnacksPickerBorder", "SnacksPickerInputBorder",
          "SnacksPickerListBorder", "SnacksPickerPreviewBorder",
          "SnacksNotifierBorderInfo", "SnacksNotifierBorderWarn",
          "SnacksNotifierBorderError", "SnacksNotifierBorderDebug",
        }) do
          vim.api.nvim_set_hl(0, group, { fg = pal.surface1, bg = bg })
        end
        vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = pal.overlay2 })
        vim.api.nvim_set_hl(0, "SnacksDashboardKey", { fg = pal.text, bold = true })
        vim.api.nvim_set_hl(0, "SnacksDashboardDesc", { fg = pal.subtext1 })
        vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { fg = pal.overlay1 })
        vim.api.nvim_set_hl(0, "SnacksDashboardFooter", { fg = pal.surface2 })
      end
      set_picker_hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_picker_hl })
    end,
    keys = {
      { "<C-p>", function() require("snacks").picker.files() end, desc = "Find files" },
      { "<leader><leader>", function() require("snacks").picker.files() end, desc = "Find files (quick)" },
      { "<C-S-f>", function() require("snacks").picker.grep() end, desc = "Grep in project" },
      { "<leader>ff", function() require("snacks").picker.files() end, desc = "Find files" },
      { "<leader>fg", function() require("snacks").picker.grep() end, desc = "Grep in project" },
      { "<leader>fw", function() require("snacks").picker.grep_word() end, desc = "Search word under cursor", mode = { "n", "x" } },
      { "<leader>fb", function() require("snacks").picker.buffers() end, desc = "Open buffers" },
      { "<leader>fr", function() require("snacks").picker.recent() end, desc = "Recent files" },
      { "<leader>fs", function() require("snacks").picker.lsp_symbols() end, desc = "Document symbols" },
      { "<leader>fS", function() require("snacks").picker.lsp_workspace_symbols() end, desc = "Workspace symbols" },
      { "<leader>fk", function() require("snacks").picker.keymaps() end, desc = "Search keymaps" },
      { "<leader>fd", function() require("snacks").picker.diagnostics() end, desc = "Project diagnostics" },
      { "<leader>gs", function() require("snacks").picker.git_status() end, desc = "Git status" },
      { "<leader>n", function() require("snacks").notifier.show_history() end, desc = "Notification history" },
    },
  },
}
