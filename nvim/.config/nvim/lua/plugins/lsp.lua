return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            { "<leader>rn", vim.lsp.buf.rename, desc = "LSP Rename", has = "rename" },
          },
        },
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--completion-style=bundled",
            "--header-insertion=iwyu",
          },
        },
        lua_ls = {},
        pyright = {},
        -- only when gopls is installed on the system
        gopls = vim.fn.executable("gopls") == 1 and {
          mason = false,
          settings = {
            gopls = {
              analyses = {
                unusedparams = true,
                shadow = true,
              },
              staticcheck = true,
            },
          },
        } or nil,
      },
    },
  },
}
