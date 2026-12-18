return {
  {
    "neovim/nvim-lspconfig",
    config = function()
      require("nvchad.configs.lspconfig").defaults()

      local servers = {
        "gopls",
        "ruff",
        "pyright",
        "rust_analyzer",
        "ts_ls",
        "eslint",
      }
      vim.lsp.enable(servers)
    end,
  },

  {
    "github/copilot.vim",
    lazy = false,
  },

  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = "cd app && npx --yes yarn install",
  },
}
