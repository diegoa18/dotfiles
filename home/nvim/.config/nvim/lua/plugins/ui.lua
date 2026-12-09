return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      float = { transparent = true, solid = false },
      integrations = {
        neotree = true,
        which_key = true,
        dropbar = { enabled = true, color_mode = false },
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
      local function set_neotree_float_hl()
        vim.api.nvim_set_hl(0, "NeoTreeFloatNormal", { bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatBorder", { fg = "#45475a", bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", { fg = "#cdd6f4", bg = "none", bold = true })
      end
      set_neotree_float_hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_neotree_float_hl })
    end,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    init = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          local arg = vim.fn.argv(0)
          if arg ~= "" and vim.fn.isdirectory(arg) == 1 then
            vim.cmd.cd(arg)
            vim.cmd("enew")
            require("neo-tree.command").execute({ action = "show", position = "right" })
          end
        end,
      })
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      { "<C-S-e>", "<cmd>Neotree toggle right<cr>", desc = "Explorador de archivos" },
      { "<leader>e", "<cmd>Neotree toggle right<cr>", desc = "Explorador de archivos" },
    },
    opts = {
      close_if_last_window = true,
      popup_border_style = "rounded",
      window = {
        position = "right",
        width = 32,
        mappings = {
          ["<space>"] = "none",
          ["n"] = { "add", config = { show_path = "relative" } },
          ["N"] = { "add_directory", config = { show_path = "relative" } },
          ["a"] = { "add", config = { show_path = "relative" } },
          ["A"] = { "add_directory", config = { show_path = "relative" } },
          ["r"] = "rename",
          ["d"] = "delete",
        },
      },
      filesystem = {
        hide_root_node = true,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
      },
      default_component_configs = {
        indent = {
          with_markers = false,
          indent_size = 2,
        },
      },
    },
  },

  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = { left = "·", right = "·" },
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│" },
      scope = { enabled = false },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      win = { border = "rounded" },
    },
  },
}
