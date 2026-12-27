return {
    'folke/which-key.nvim',
    event = 'VimEnter',
    config = function()
        -- gain access to the which key plugin
        local which_key = require('which-key')

        -- call the setup function with default properties
        which_key.setup()

        -- Register prefixes for the different key mappings using v3 .add() API
        which_key.add({
            { "<leader>/", group = "Comments" },
            { "<leader>a", group = "[A]I opencode" },
            { "<leader>c", group = "[C]ode" },
            { "<leader>d", group = "[D]ebug" },
            { "<leader>e", group = "[E]xplorer" },
            { "<leader>f", group = "[F]ind" },
            { "<leader>g", group = "[G]it" },
            { "<leader>J", group = "[J]ava" },
            { "<leader>w", group = "[W]indow" },
            { "<leader>m", group = "[M]arkdown" },
            { "<leader>M", group = "[M]aven" },
            { "<leader>y", group = "[Y]ank Path" },
            { "<leader>s", group = "[S]pring" },
        })
    end
}
