local prettier = { "prettier" }

-- filetypes that are only formatted when asked to with <leader>cf, never on save
local manual_only = { java = true }

return {
    "stevearc/conform.nvim",
    config = function()
        local conform = require("conform")

        conform.setup({
            formatters_by_ft = {
                lua = { "stylua" },
                sh = { "shfmt" },
                bash = { "shfmt" },
                rust = { "rustfmt" },
                javascript = prettier,
                javascriptreact = prettier,
                typescript = prettier,
                typescriptreact = prettier,
                json = prettier,
                jsonc = prettier,
                html = prettier,
                css = prettier,
                scss = prettier,
                yaml = prettier,
                markdown = prettier,
            },
            -- use the language server when there is no formatter listed above (java)
            default_format_opts = { lsp_format = "fallback" },
            format_on_save = function(bufnr)
                if vim.g.disable_autoformat or manual_only[vim.bo[bufnr].filetype] then
                    return
                end
                return { timeout_ms = 2000 }
            end,
        })

        -- set up a vim motion for <Space> + c + f to format the file, or the selection in visual mode
        vim.keymap.set({ "n", "x" }, "<leader>cf", function()
            conform.format({ timeout_ms = 5000 })
        end, { desc = "[C]ode [F]ormat" })
        -- set up a vim motion for <Space> + c + <Shift>F to turn format on save off and on
        vim.keymap.set("n", "<leader>cF", function()
            vim.g.disable_autoformat = not vim.g.disable_autoformat
            vim.notify("Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
        end, { desc = "[C]ode Toggle [F]ormat On Save" })
    end,
}
