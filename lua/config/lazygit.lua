local M = {}

-- Open lazygit in a floating terminal, for the repository of the current file
function M.open()
    if vim.fn.executable("lazygit") == 0 then
        vim.notify("lazygit is not installed (sudo pacman -S lazygit)", vim.log.levels.WARN)
        return
    end
    local cwd = vim.fs.root(0, ".git") or vim.fn.getcwd()
    local width, height = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.9)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2) - 1,
        border = "rounded",
    })
    -- send <Esc> straight to lazygit instead of waiting for the <Esc><Esc> terminal mapping
    vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf, nowait = true })
    vim.fn.jobstart({ "lazygit" }, {
        term = true,
        cwd = cwd,
        on_exit = function()
            if vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_delete(buf, { force = true })
            end
            -- reload files that lazygit changed on disk
            vim.cmd.checktime()
        end,
    })
    vim.cmd.startinsert()
end

return M
