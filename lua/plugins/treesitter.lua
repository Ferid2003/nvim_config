-- languages to install parsers for
local parsers = { "vim", "vimdoc", "lua", "java", "javascript", "typescript", "html", "css", "json", "tsx", "markdown", "markdown_inline", "gitignore", "xml", "properties", "yaml",
    "bash", "dockerfile", "helm", "gotmpl", "rust", "toml", "latex" }

return {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
        -- ts-autotag utilizes treesitter to understand the code structure to automatically close tsx tags
        "windwp/nvim-ts-autotag"
    },
    -- the main branch is the one that supports Neovim 0.12+, it needs the tree-sitter cli and does not support lazy loading
    branch = "main",
    lazy = false,
    -- when the plugin builds run the TSUpdate command to ensure all our parsers are updated
    build = ':TSUpdate',
    config = function()
        -- install any missing parsers (does nothing for the ones already installed)
        require("nvim-treesitter").install(parsers)

        -- .properties files use the jproperties filetype
        vim.treesitter.language.register("properties", "jproperties")

        -- the main branch no longer enables highlighting for us, so start it for every filetype that has a parser
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter_highlight", { clear = true }),
            callback = function(ev)
                local lang = vim.treesitter.language.get_lang(ev.match)
                if lang and vim.treesitter.language.add(lang) then
                    vim.treesitter.start(ev.buf, lang)
                    -- fold based on the code structure
                    vim.wo[0][0].foldmethod = "expr"
                    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                end
            end,
        })

        -- automatically close and rename paired tags
        require('nvim-ts-autotag').setup({
            opts = {
                enable_close = true,           -- Auto close tags
                enable_rename = true,          -- Auto rename paired tags
                enable_close_on_slash = true,  -- Auto close on trailing </
            },
        })
    end
}
