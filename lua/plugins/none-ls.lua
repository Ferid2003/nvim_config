return {
    "nvimtools/none-ls.nvim",
    dependencies = {
        "nvimtools/none-ls-extras.nvim",
    },
    config = function()
        -- get access to the none-ls functions
        local null_ls = require("null-ls")
        -- run the setup function for none-ls to setup our linters, formatting is handled by conform.lua
        null_ls.setup({
            sources = {
                -- setup eslint linter for javascript
                -- only in projects that have an eslint config, it reports an error everywhere else
                require("none-ls.diagnostics.eslint_d").with({
                    runtime_condition = function(params)
                        return vim.fs.root(params.bufname, function(name)
                            return name:match("^eslint%.config%.") or name:match("^%.eslintrc")
                        end) ~= nil
                    end,
                }),
            }
        })
    end
}
