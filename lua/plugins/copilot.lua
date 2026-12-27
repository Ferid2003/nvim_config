return {
  {
    "github/copilot.vim",
    lazy = false,
    config = function()
      vim.g.copilot_no_tab_map = true

      vim.keymap.set("i", "<C-CR>", 'copilot#Accept("\\<CR>")', {
          expr = true,
          replace_keycodes = false
      })

      vim.keymap.set("n", "<leader>cp", ":Copilot panel<CR>", { silent = true })
    end,
  },
}
