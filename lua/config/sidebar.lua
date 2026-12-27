-- A stable sidebar on the right for terminal tools such as opencode.
-- It keeps its width when other windows such as the file explorer open or close,
-- and remembers the width you resized it to, also after restarting neovim.
local M = {}

local filetypes = { opencode = true }
local buffers = {} -- terminal buffer for every tool started with M.toggle

local function sidebar_win()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if filetypes[vim.bo[vim.api.nvim_win_get_buf(win)].filetype] then
            return win
        end
    end
end

-- Uppercase global variables are saved between sessions, see :help shada-!
local function get_width()
    local width = vim.g.SIDEBAR_WIDTH or math.floor(vim.o.columns * 0.35)
    return math.max(20, math.min(width, vim.o.columns - 40))
end

local function pin(win)
    vim.wo[win][0].winfixwidth = true -- do not change the width when windows are equalized
    vim.wo[win][0].number = false
    vim.wo[win][0].relativenumber = false
    vim.wo[win][0].signcolumn = "no"
    vim.api.nvim_win_set_width(win, get_width())
end

-- Grow (or shrink with a negative amount) the sidebar, from any window
function M.resize(amount)
    local win = sidebar_win()
    if win then
        vim.g.SIDEBAR_WIDTH = vim.api.nvim_win_get_width(win) + amount
        vim.api.nvim_win_set_width(win, get_width())
    end
end

-- Show or hide a command in the sidebar, it keeps running while hidden
function M.toggle(name, cmd)
    local buf = buffers[name]
    if buf and vim.api.nvim_buf_is_valid(buf) then
        local win = vim.fn.bufwinid(buf)
        if win ~= -1 then
            if #vim.api.nvim_tabpage_list_wins(0) > 1 then
                vim.api.nvim_win_close(win, false)
            end
            return
        end
        vim.cmd("botright vsplit")
        vim.api.nvim_win_set_buf(0, buf)
        pin(0)
        vim.cmd.startinsert()
        return
    end

    buf = vim.api.nvim_create_buf(false, true)
    buffers[name] = buf
    vim.bo[buf].bufhidden = "hide"
    vim.cmd("botright vsplit")
    vim.api.nvim_win_set_buf(0, buf)
    vim.fn.jobstart(cmd, {
        term = true,
        on_exit = function(_, code)
            -- keep the output visible when the command failed
            if code == 0 and vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_delete(buf, { force = true })
            end
            buffers[name] = nil
        end,
    })
    vim.bo[buf].filetype = name
    vim.cmd.startinsert()
end

function M.setup()
    local group = vim.api.nvim_create_augroup("sidebar", { clear = true })

    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = vim.tbl_keys(filetypes),
        callback = function(ev)
            local win = vim.fn.bufwinid(ev.buf)
            if win ~= -1 then
                pin(win)
            end
            -- send <Esc> straight to the tool instead of waiting for the <Esc><Esc> terminal mapping
            vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = ev.buf, nowait = true })
            vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { buffer = ev.buf, desc = "Move focus to the left window" })
        end,
    })
    -- start typing right away when moving into the sidebar
    vim.api.nvim_create_autocmd("WinEnter", {
        group = group,
        callback = function()
            if filetypes[vim.bo.filetype] and vim.bo.buftype == "terminal" then
                vim.cmd.startinsert()
            end
        end,
    })
    -- remember the width when it was resized with the mouse or window commands
    vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        callback = function(ev)
            local win = tonumber(ev.match)
            if filetypes[vim.bo[ev.buf].filetype] and win and vim.api.nvim_win_is_valid(win) then
                local width = vim.api.nvim_win_get_width(win)
                if width < vim.o.columns - 1 then
                    vim.g.SIDEBAR_WIDTH = width
                end
            end
        end,
    })

    vim.keymap.set({ "n", "t" }, "<M-=>", function() M.resize(5) end, { desc = "Sidebar Wider" })
    vim.keymap.set({ "n", "t" }, "<M-->", function() M.resize(-5) end, { desc = "Sidebar Narrower" })
end

return M
