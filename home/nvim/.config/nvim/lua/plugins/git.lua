return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add          = { text = "▎" },
        change       = { text = "▎" },
        delete       = { text = "▁" },
        topdelete    = { text = "▔" },
        changedelete = { text = "▎" },
      },
      current_line_blame = false,
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("n", "]h", function() gs.nav_hunk("next") end, "Siguiente cambio Git")
        map("n", "[h", function() gs.nav_hunk("prev") end, "Cambio Git anterior")
        map("n", "<leader>gp", gs.preview_hunk, "Previsualizar cambio (hunk)")
        map("n", "<leader>gr", gs.reset_hunk, "Deshacer cambio (hunk)")
        map("n", "<leader>gb", gs.toggle_current_line_blame, "Toggle Git blame en línea")
      end,
    },
  },
}
