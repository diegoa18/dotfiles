return {
  {
    "folke/snacks.nvim",
    priority = 900,
    lazy = false,
    opts = {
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
        local bg = "none"
        local border = "#45475a"
        for _, group in ipairs({
          "SnacksPicker", "SnacksPickerNormal", "SnacksPickerInput",
          "SnacksPickerList", "SnacksPickerPreview",
        }) do
          vim.api.nvim_set_hl(0, group, { bg = bg })
        end
        for _, group in ipairs({
          "SnacksPickerBorder", "SnacksPickerInputBorder",
          "SnacksPickerListBorder", "SnacksPickerPreviewBorder",
        }) do
          vim.api.nvim_set_hl(0, group, { fg = border, bg = bg })
        end
      end
      set_picker_hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_picker_hl })
    end,
    keys = {
      { "<C-p>", function() require("snacks").picker.files() end, desc = "Buscar archivos" },
      { "<leader><leader>", function() require("snacks").picker.files() end, desc = "Buscar archivos (rápido)" },
      { "<C-S-f>", function() require("snacks").picker.grep() end, desc = "Buscar texto en proyecto" },
      { "<leader>ff", function() require("snacks").picker.files() end, desc = "Buscar archivos" },
      { "<leader>fg", function() require("snacks").picker.grep() end, desc = "Grep en proyecto" },
      { "<leader>fw", function() require("snacks").picker.grep_word() end, desc = "Buscar palabra bajo cursor", mode = { "n", "x" } },
      { "<leader>fb", function() require("snacks").picker.buffers() end, desc = "Buffers abiertos" },
      { "<leader>fr", function() require("snacks").picker.recent() end, desc = "Archivos recientes" },
      { "<leader>fs", function() require("snacks").picker.lsp_symbols() end, desc = "Símbolos en archivo actual" },
      { "<leader>fS", function() require("snacks").picker.lsp_workspace_symbols() end, desc = "Funciones/símbolos en todo el proyecto" },
      { "<leader>fk", function() require("snacks").picker.keymaps() end, desc = "Buscar atajos (keymaps)" },
      { "<leader>fd", function() require("snacks").picker.diagnostics() end, desc = "Diagnósticos del proyecto" },
      { "<leader>gs", function() require("snacks").picker.git_status() end, desc = "Git status" },
    },
  },
}
