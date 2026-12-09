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

      -- Capacidades globales para todos los LSP (Neovim 0.11+ / 0.12)
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Ajuste para Lua (reconocer globales de Neovim como `vim`)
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

      -- Soporte para R (usa el paquete CRAN `languageserver` vía Rscript)
      vim.lsp.enable("r_language_server")

      -- Atajos al conectarse un LSP (estilo Zed + Neovim)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end

          map("gd", function() require("snacks").picker.lsp_definitions() end, "Ir a definición")
          map("gr", function() require("snacks").picker.lsp_references() end, "Ver referencias")
          map("gi", function() require("snacks").picker.lsp_implementations() end, "Ir a implementación")
          map("K", vim.lsp.buf.hover, "Documentación flotante")
          map("<F2>", vim.lsp.buf.rename, "Renombrar símbolo")
          map("<leader>rn", vim.lsp.buf.rename, "Renombrar símbolo")
          map("<leader>ca", vim.lsp.buf.code_action, "Acciones de código (Quick Fix)")
          map("<A-CR>", vim.lsp.buf.code_action, "Acciones de código (Quick Fix)")
          map("]d", function() vim.diagnostic.jump({ count = 1 }) end, "Siguiente error/aviso")
          map("[d", function() vim.diagnostic.jump({ count = -1 }) end, "Error/aviso anterior")
        end,
      })

      -- Bordes redondeados para diagnósticos flotantes
      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        float = { border = "rounded" },
      })
    end,
  },
}
