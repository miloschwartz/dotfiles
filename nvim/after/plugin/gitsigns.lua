require('gitsigns').setup {
    signs = {
        add          = { text = '┃' },
        change       = { text = '┃' },
        delete       = { text = '_' },
        topdelete    = { text = '‾' },
        changedelete = { text = '~' },
        untracked    = { text = '┆' },
    },
    signcolumn = true,  -- Toggle with `:Gitsigns toggle_signs`
    numhl      = false, -- Toggle with `:Gitsigns toggle_numhl`
    linehl     = false, -- Toggle with `:Gitsigns toggle_linehl`
    word_diff  = false, -- Toggle with `:Gitsigns toggle_word_diff`
    watch_gitdir = {
        follow_files = true
    },
    auto_attach = true,
    attach_to_untracked = false,
    current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
    current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = 'eol', -- 'eol' | 'overlay' | 'right_align'
        delay = 1000,
        ignore_whitespace = false,
        virt_text_priority = 100,
    },
    current_line_blame_formatter = '<author>, <author_time:%Y-%m-%d> - <summary>',
    -- current_line_blame_formatter_opts = {
    --     relative_time = false,
    -- },
    sign_priority = 6,
    update_debounce = 100,
    status_formatter = nil, -- Use default
    max_file_length = 40000, -- Disable if file is longer than this (in lines)
    preview_config = {
        -- Options passed to nvim_open_win
        border = 'single',
        style = 'minimal',
        relative = 'cursor',
        row = 0,
        col = 1
    },
    on_attach = function(bufnr)
        local gs = require('gitsigns')
        local map = function(mode, l, r, desc)
            vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
        end

        -- ]c / [c are taken by treesitter-textobjects (class), so use ]h / [h
        map("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
        map("n", "[h", function() gs.nav_hunk("prev") end, "Prev hunk")

        -- <leader>h is window-left, so hunk actions live under <leader>g
        map("n", "<leader>gp", gs.preview_hunk_inline, "Preview hunk inline")
        map("n", "<leader>gt", gs.toggle_deleted, "Toggle deleted lines inline")
        map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
        map("v", "<leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset selection")
        map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
    end,
}

-- One quickfix entry per changed file (vs HEAD, plus untracked files),
-- positioned at the file's first change
local function changed_files_qflist()
    local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
    if vim.v.shell_error ~= 0 or not root then
        print('Not in a git repo')
        return
    end

    local items, seen = {}, {}
    local current
    for _, line in ipairs(vim.fn.systemlist({ 'git', '-C', root, 'diff', '--no-color', '--no-ext-diff', '-U0', 'HEAD' })) do
        local path = line:match('^%+%+%+ b/(.+)$')
        if path then
            current = { filename = root .. '/' .. path, lnum = 1, text = 'modified' }
            seen[path] = true
            table.insert(items, current)
        elseif line:match('^%+%+%+ /dev/null') then
            current = nil -- deleted file, nothing to open
        elseif current and current.text == 'modified' then
            local start = line:match('^@@ %-%S+ %+(%d+)')
            if start then
                current.lnum = math.max(tonumber(start), 1)
                current.text = 'changed'
            end
        end
    end

    for _, path in ipairs(vim.fn.systemlist({ 'git', '-C', root, 'ls-files', '--others', '--exclude-standard' })) do
        if not seen[path] then
            table.insert(items, { filename = root .. '/' .. path, lnum = 1, text = 'new file' })
        end
    end

    vim.fn.setqflist({}, 'r', { title = 'Changed files', items = items })
    vim.cmd('copen')
end

-- Review mode: show every uncommitted change inline (deleted lines, added-line
-- highlight, word diff) and put each changed file in the quickfix list.
-- Step through files with <C-n> / <C-m>, and hunks within a file with ]h / [h.
local reviewing = false
local function set_review(on)
    local gs = require('gitsigns')
    reviewing = on
    gs.toggle_deleted(on)
    gs.toggle_linehl(on)
    gs.toggle_word_diff(on)
    if on then
        changed_files_qflist()
    else
        vim.cmd('cclose')
    end
end

vim.keymap.set("n", "<leader>gd", function() set_review(not reviewing) end, { desc = "Toggle inline review of changes" })
vim.keymap.set("n", "<leader>gq", function() set_review(false) end, { desc = "Stop reviewing changes" })
