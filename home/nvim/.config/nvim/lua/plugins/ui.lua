return {
  {
    "nvim-tree/nvim-web-devicons",
    opts = {
      color_icons = true,
      default = true,
      override_by_extension = {
        ["py"] = { icon = "", color = "#d9b97e", name = "Py" },
        ["r"] = { icon = "󰟔", color = "#7ea6d9", name = "R" },
        ["R"] = { icon = "󰟔", color = "#7ea6d9", name = "R" },
        ["lua"] = { icon = "", color = "#7aa2d9", name = "Lua" },
        ["go"] = { icon = "", color = "#7dc4d4", name = "Go" },
        ["rs"] = { icon = "", color = "#d49a7d", name = "Rs" },
        ["sh"] = { icon = "", color = "#98c390", name = "Sh" },
        ["md"] = { icon = "", color = "#b4befe", name = "Md" },
      },
    },
  },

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

      local function set_minimal_ui_hl()
        -- Transparent Neo-tree popups
        vim.api.nvim_set_hl(0, "NeoTreeFloatNormal", { bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatBorder", { fg = "#45475a", bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", { fg = "#cdd6f4", bg = "none", bold = true })

        -- Neutral/silver tree tones
        vim.api.nvim_set_hl(0, "NeoTreeRootName", { fg = "#cdd6f4", bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryIcon", { fg = "#9399b2" })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryName", { fg = "#bac2de" })
        vim.api.nvim_set_hl(0, "NeoTreeFileName", { fg = "#cdd6f4" })
        vim.api.nvim_set_hl(0, "NeoTreeDimText", { fg = "#585b70" })

        -- Git status and diagnostic colors in tree text
        vim.api.nvim_set_hl(0, "NeoTreeGitModified", { fg = "#e5c890" })
        vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", { fg = "#a6d189" })
        vim.api.nvim_set_hl(0, "NeoTreeGitAdded", { fg = "#a6d189" })
        vim.api.nvim_set_hl(0, "NeoTreeGitStaged", { fg = "#81c8be" })
        vim.api.nvim_set_hl(0, "NeoTreeGitDeleted", { fg = "#e78284" })
        vim.api.nvim_set_hl(0, "NeoTreeGitConflict", { fg = "#e78284", bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeGitIgnored", { fg = "#6c7086" })
        vim.api.nvim_set_hl(0, "NeoTreeDiagnosticError", { fg = "#e78284" })
        vim.api.nvim_set_hl(0, "NeoTreeDiagnosticWarn", { fg = "#e5c890" })
        vim.api.nvim_set_hl(0, "NeoTreeCursorLine", { bg = "#23232b" })

        -- Fully transparent statusline
        vim.api.nvim_set_hl(0, "StatusLine", { bg = "none" })
        vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "none" })
      end

      set_minimal_ui_hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_minimal_ui_hl })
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
      { "<C-S-e>", "<cmd>Neotree toggle right<cr>", desc = "File explorer" },
      { "<leader>e", "<cmd>Neotree toggle right<cr>", desc = "File explorer" },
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
        name = {
          use_git_status_colors = true,
        },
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
    opts = function()
      local minimal_theme = {
        normal = {
          a = { fg = "#cdd6f4", bg = "NONE", gui = "bold" },
          b = { fg = "#9399b2", bg = "NONE" },
          c = { fg = "#bac2de", bg = "NONE" },
        },
        insert = {
          a = { fg = "#a6e3a1", bg = "NONE", gui = "bold" },
          b = { fg = "#9399b2", bg = "NONE" },
          c = { fg = "#bac2de", bg = "NONE" },
        },
        visual = {
          a = { fg = "#cba6f7", bg = "NONE", gui = "bold" },
          b = { fg = "#9399b2", bg = "NONE" },
          c = { fg = "#bac2de", bg = "NONE" },
        },
        replace = {
          a = { fg = "#f38ba8", bg = "NONE", gui = "bold" },
          b = { fg = "#9399b2", bg = "NONE" },
          c = { fg = "#bac2de", bg = "NONE" },
        },
        command = {
          a = { fg = "#f9e2af", bg = "NONE", gui = "bold" },
          b = { fg = "#9399b2", bg = "NONE" },
          c = { fg = "#bac2de", bg = "NONE" },
        },
        inactive = {
          a = { fg = "#585b70", bg = "NONE" },
          b = { fg = "#585b70", bg = "NONE" },
          c = { fg = "#585b70", bg = "NONE" },
        },
      }

      return {
        options = {
          theme = minimal_theme,
          globalstatus = true,
          component_separators = { left = "·", right = "·" },
          section_separators = { left = "", right = "" },
        },
        sections = {
          lualine_a = {
            {
              "mode",
              fmt = function(str)
                return "● " .. str
              end,
            },
          },
          lualine_b = {
            { "branch", icon = "", color = { fg = "#9399b2", bg = "NONE" } },
            { "diff" },
            { "diagnostics" },
          },
          lualine_c = {
            { "filename", path = 1, color = { fg = "#cdd6f4", bg = "NONE" } },
          },
          lualine_x = {
            { "filetype", colored = false, color = { fg = "#9399b2", bg = "NONE" } },
          },
          lualine_y = {
            { "progress", color = { fg = "#7f849c", bg = "NONE" } },
          },
          lualine_z = {
            { "location", color = { fg = "#a6adc8", bg = "NONE" } },
          },
        },
      }
    end,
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
