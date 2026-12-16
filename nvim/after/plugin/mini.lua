require("mini.move").setup( {
    -- Module mappings. Use `''` (empty string) to disable one.
    mappings = {
        -- Move visual selection in Visual mode. Defaults are Alt (Meta) + hjkl.
        left = '<S-h>',
        up = '<S-k>',
        right = '<S-l>',
        down = '<S-j>',

        -- Move current line in Normal mode
        line_left = '<M-h>',
        line_right = '<M-l>',
        line_down = '<M-j>',
        line_up = '<M-k>',
    },

    -- Options which control moving behavior
    options = {
        -- Automatically reindent selection during linewise vertical move
        reindent_linewise = true,
    },
})

-- Minimap on the right edge showing git changes, diagnostics and search matches
local map = require("mini.map")
map.setup({
    integrations = {
        map.gen_integration.gitsigns(),
        map.gen_integration.diagnostic(),
        map.gen_integration.builtin_search(),
    },
    symbols = {
        encode = map.gen_encode_symbols.dot("4x2"),
    },
    window = {
        side = "right",
        width = 12,
        winblend = 25,
        show_integration_count = false,
    },
})

-- Open on startup; the map follows whichever window is current
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function() MiniMap.open() end,
})

vim.keymap.set("n", "<leader>mm", MiniMap.toggle, { desc = "Toggle minimap" })
vim.keymap.set("n", "<leader>mf", MiniMap.toggle_focus, { desc = "Focus minimap" })
