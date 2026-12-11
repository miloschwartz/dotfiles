-- nvim-treesitter's (archived) master branch registers query predicates and
-- directives with `all = false`, expecting one node per capture. Neovim 0.12
-- removed that option and always passes a list of nodes, which crashes them
-- (e.g. markdown code fences in LSP hover). Hand those handlers the last node
-- of each capture, as before. Remove once on nvim-treesitter's main branch.
local query = vim.treesitter.query

for _, name in ipairs({ 'add_predicate', 'add_directive' }) do
    local original = query[name]
    query[name] = function(n, handler, opts)
        if type(opts) == 'table' and opts.all == false then
            local wrapped = handler
            handler = function(match, ...)
                local single = {}
                for id, nodes in pairs(match) do
                    single[id] = type(nodes) == 'table' and nodes[#nodes] or nodes
                end
                return wrapped(single, ...)
            end
        end
        return original(n, handler, opts)
    end
end
