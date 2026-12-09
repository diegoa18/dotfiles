return {
  {
    "mason-org/mason.nvim",
    opts = {
      ui = { border = "rounded" },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Global LSP capabilities (Neovim 0.11+ / 0.12)
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Lua settings (recognize Neovim globals like `vim`)
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim", "Snacks" } },
            workspace = { checkThirdParty = false },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "pyright",
          "clangd",
          "lua_ls",
          "gopls",
          "rust_analyzer",
        },
        automatic_enable = true,
      })

      -- R support (uses CRAN `languageserver` via Rscript)
      vim.lsp.enable("r_language_server")

      -- Keymaps on LSP attach
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end

          map("gd", function() require("snacks").picker.lsp_definitions() end, "Go to definition")
          map("gr", function() require("snacks").picker.lsp_references() end, "Show references")
          map("gi", function() require("snacks").picker.lsp_implementations() end, "Go to implementation")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("<F2>", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code actions (Quick Fix)")
          map("<A-CR>", vim.lsp.buf.code_action, "Code actions (Quick Fix)")
          map("]d", function() vim.diagnostic.jump({ count = 1 }) end, "Next diagnostic")
          map("[d", function() vim.diagnostic.jump({ count = -1 }) end, "Previous diagnostic")
        end,
      })

      -- Rounded borders for diagnostic floats
      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        float = { border = "rounded" },
      })
    end,
  },
}
