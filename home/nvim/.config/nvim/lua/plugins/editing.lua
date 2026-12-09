return {
  {
    "echasnovski/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },
  {
    "echasnovski/mini.surround",
    event = "VeryLazy",
    opts = {
      mappings = {
        add = "gsa",            -- Add surrounding (e.g. gsa + iw + ")
        delete = "gsd",         -- Delete surrounding (e.g. gsd + ")
        replace = "gsr",        -- Replace surrounding (e.g. gsr + " + ')
        find = "gsf",           -- Find surrounding to the right
        find_left = "gsF",      -- Find surrounding to the left
        highlight = "gsh",      -- Highlight surrounding
        update_n_lines = "gsn", -- Update search lines
      },
    },
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        search = { enabled = false },
      },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash: Jump to text" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash: Select Treesitter block" },
    },
  },
}
