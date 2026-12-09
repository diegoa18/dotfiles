return {
  {
    "vyfor/cord.nvim",
    event = "VeryLazy",
    opts = {
      editor = {
        client = "neovim",
        tooltip = "Neovim",
      },
      display = {
        theme = "catppuccin",
        flavor = "dark",
        view = "full",
      },
      idle = {
        enabled = true,
        timeout = 300000, -- 5 minutes
        smart_idle = true,
      },
    },
  },
}
