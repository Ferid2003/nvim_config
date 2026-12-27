-- font size of the separate kitty window, the sidebar always uses the font size of the terminal
local window_font_size = 10

return {
    {
        "nickjvandyke/opencode.nvim",
        branch = "main", -- supports opencode v2
        config = function()
            vim.o.autoread = true -- reload files that opencode edited

            local function toggle()
                require("config.sidebar").toggle("opencode", { "opencode" })
            end
            vim.keymap.set("n", "<leader>.", toggle, { desc = "Toggle opencode" })
            vim.keymap.set({ "n", "t" }, "<C-.>", toggle, { desc = "Toggle opencode" })

            vim.keymap.set("n", "<leader>ac", function()
                require("config.sidebar").toggle("opencode", { "opencode", "--continue" })
            end, { desc = "[C]ontinue Last Session" })
            -- a separate window with a smaller font, it connects to neovim because it runs in the same directory
            vim.keymap.set("n", "<leader>aw", function()
                vim.system({ "kitty", "--detach", "-o", "font_size=" .. window_font_size, "--directory", vim.fn.getcwd(), "opencode" })
            end, { desc = "opencode In Its Own [W]indow (Small Font)" })

            -- add the current file, or the file under the cursor in the file explorer, to the opencode prompt
            vim.keymap.set("n", "<leader>ab", function()
                local path = vim.api.nvim_buf_get_name(0)
                if vim.bo.filetype == "NvimTree" then
                    local node = require("nvim-tree.api").tree.get_node_under_cursor()
                    path = node and node.absolute_path or ""
                end
                if path ~= "" then
                    require("opencode").mention(path)
                end
            end, { desc = "Add [B]uffer Or File To opencode" })
            vim.keymap.set("x", "<leader>as", function()
                return require("opencode").operator()
            end, { desc = "[S]end Selection To opencode", expr = true })

            -- mention code in the opencode prompt
            vim.keymap.set({ "n", "x" }, "go", function()
                return require("opencode").operator()
            end, { desc = "Add range to opencode", expr = true })
            vim.keymap.set("n", "goo", function()
                return require("opencode").operator() .. "_"
            end, { desc = "Add line to opencode", expr = true })

            vim.keymap.set("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
            vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement under cursor", noremap = true })
        end,
    },
}
