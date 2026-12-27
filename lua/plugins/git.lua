return {
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            local gitsigns = require("gitsigns")
            -- setup gitsigns with default properties
            gitsigns.setup({})

            -- jump between changes with ]c and [c, keeping the built in behaviour in diff mode
            local function jump(key, direction)
                vim.keymap.set("n", key, function()
                    if vim.wo.diff then
                        vim.cmd.normal({ key, bang = true })
                    else
                        gitsigns.nav_hunk(direction)
                    end
                end, { desc = "Git " .. direction .. " change" })
            end
            jump("]c", "next")
            jump("[c", "prev")

            -- stage (or unstage) and reset the change under the cursor, or only the selected lines in visual mode
            local function selection()
                return { vim.fn.line("."), vim.fn.line("v") }
            end
            vim.keymap.set("n", "<leader>gs", gitsigns.stage_hunk, { desc = "[G]it Toggle [S]tage Hunk" })
            vim.keymap.set("n", "<leader>gr", gitsigns.reset_hunk, { desc = "[G]it [R]eset Hunk" })
            vim.keymap.set("x", "<leader>gs", function() gitsigns.stage_hunk(selection()) end, { desc = "[G]it [S]tage Selection" })
            vim.keymap.set("x", "<leader>gr", function() gitsigns.reset_hunk(selection()) end, { desc = "[G]it [R]eset Selection" })
            -- show who last changed the current line
            vim.keymap.set("n", "<leader>gl", function() gitsigns.blame_line({ full = true }) end, { desc = "[G]it Blame [L]ine" })

            -- Set a vim motion to <Space> + g + h to preview changes to the file under the cursor in normal mode
            vim.keymap.set("n", "<leader>gh", ":Gitsigns preview_hunk<CR>", {desc="[G]it Preview [H]unk"})
        end
    },
    {
        "tpope/vim-fugitive",
        config = function()
            -- Set a vim motion to <Space> + g + b to view the most recent contributers to the file
            vim.keymap.set("n", "<leader>gb", ":Git blame<cr>", {desc="[G]it [B]lame"})
            -- Set a vim motion to <Space> + g + <Shift>A to all files changed to the staging area
            vim.keymap.set("n", "<leader>gA", ":Git add .<cr>", {desc = "[G]it Add [A]ll"})
            -- Set a vim motion to <Space> + g + a to add the current file and changes to the staging area
            vim.keymap.set("n", "<leader>ga", ":Git add %<cr>", {desc = "[G]it [A]dd"})
            -- Set a vim motion to <Space> + g + c to commit the current chages
            vim.keymap.set("n", "<leader>gc", ":Git commit", {desc = "[G]it [C]ommit"})
            -- Set a vim motion to <Space> + g + p to push the commited changes to the remote repository
            vim.keymap.set("n", "<leader>gp", ":Git push", {desc = "[G]it [P]ush"})
            -- Set a vim motion to <Space> + g + <Ctrl>C to clone the repository
            vim.keymap.set("n", "<leader>gC", ":Git clone", {desc = "[G]it [C]lone"})
        end
    }
}
