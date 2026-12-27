return {
    -- renders markdown (headings, tables, checkboxes, code blocks, :emoji: shortcodes) inside the buffer
    "OXY2DEV/markview.nvim",
    lazy = false, -- the plugin lazy loads itself
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
        { "<leader>mt", "<cmd>Markview toggle<cr>", desc = "[M]arkdown [T]oggle Rendering" },
        { "<leader>ms", "<cmd>Markview splitToggle<cr>", desc = "[M]arkdown [S]plit Preview" },
    },
    init = function()
        -- wrap long paragraphs at word boundaries, wrapping is off everywhere else
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("markdown_wrap", { clear = true }),
            pattern = "markdown",
            callback = function()
                vim.wo[0][0].wrap = true
                vim.wo[0][0].linebreak = true
            end,
        })
    end,
    opts = {
        preview = { icon_provider = "devicons" },
    },
}
