local function get_minimal_lualine_theme()
  local p = require("catppuccin.palettes").get_palette()
  return {
    normal = {
      a = { fg = p.text, bg = "NONE", gui = "bold" },
      b = { fg = p.overlay2, bg = "NONE" },
      c = { fg = p.subtext1, bg = "NONE" },
    },
    insert = {
      a = { fg = p.green, bg = "NONE", gui = "bold" },
      b = { fg = p.overlay2, bg = "NONE" },
      c = { fg = p.subtext1, bg = "NONE" },
    },
    visual = {
      a = { fg = p.mauve, bg = "NONE", gui = "bold" },
      b = { fg = p.overlay2, bg = "NONE" },
      c = { fg = p.subtext1, bg = "NONE" },
    },
    replace = {
      a = { fg = p.red, bg = "NONE", gui = "bold" },
      b = { fg = p.overlay2, bg = "NONE" },
      c = { fg = p.subtext1, bg = "NONE" },
    },
    command = {
      a = { fg = p.yellow, bg = "NONE", gui = "bold" },
      b = { fg = p.overlay2, bg = "NONE" },
      c = { fg = p.subtext1, bg = "NONE" },
    },
    inactive = {
      a = { fg = p.surface2, bg = "NONE" },
      b = { fg = p.surface2, bg = "NONE" },
      c = { fg = p.surface2, bg = "NONE" },
    },
  }
end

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
        local p = require("catppuccin.palettes").get_palette()

        -- Transparent Neo-tree popups
        vim.api.nvim_set_hl(0, "NeoTreeFloatNormal", { bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatBorder", { fg = p.surface1, bg = "none" })
        vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", { fg = p.text, bg = "none", bold = true })

        -- Neutral tree tones adapted to dark/light palette
        vim.api.nvim_set_hl(0, "NeoTreeRootName", { fg = p.text, bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryIcon", { fg = p.overlay2 })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryName", { fg = p.subtext1 })
        vim.api.nvim_set_hl(0, "NeoTreeFileName", { fg = p.text })
        vim.api.nvim_set_hl(0, "NeoTreeDimText", { fg = p.surface2 })
        vim.api.nvim_set_hl(0, "NeoTreeCursorLine", { bg = p.surface0 })

        -- Git status and diagnostic colors in tree text
        vim.api.nvim_set_hl(0, "NeoTreeGitModified", { fg = p.yellow })
        vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", { fg = p.green })
        vim.api.nvim_set_hl(0, "NeoTreeGitAdded", { fg = p.green })
        vim.api.nvim_set_hl(0, "NeoTreeGitStaged", { fg = p.teal })
        vim.api.nvim_set_hl(0, "NeoTreeGitDeleted", { fg = p.red })
        vim.api.nvim_set_hl(0, "NeoTreeGitConflict", { fg = p.red, bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeGitIgnored", { fg = p.overlay0 })
        vim.api.nvim_set_hl(0, "NeoTreeDiagnosticError", { fg = p.red })
        vim.api.nvim_set_hl(0, "NeoTreeDiagnosticWarn", { fg = p.yellow })

        -- Fully transparent statusline
        vim.api.nvim_set_hl(0, "StatusLine", { bg = "none" })
        vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "none" })

        -- Refresh lualine theme when switching dark/light
        local ok, lualine = pcall(require, "lualine")
        if ok then
          lualine.setup({ options = { theme = get_minimal_lualine_theme() } })
        end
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
      return {
        options = {
          theme = get_minimal_lualine_theme(),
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
            { "branch", icon = "" },
            { "diff" },
            { "diagnostics" },
          },
          lualine_c = {
            { "filename", path = 1 },
          },
          lualine_x = {
            { "filetype", colored = false },
          },
          lualine_y = {
            { "progress" },
          },
          lualine_z = {
            { "location" },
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
