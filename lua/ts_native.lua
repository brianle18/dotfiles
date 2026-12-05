-- Keep nvim-treesitter for parser installation and queries.
-- Install missing parsers with :TSInstall <language>.
require("nvim-treesitter").setup({})

vim.filetype.add({
    pattern = {
        ["%.env.*"] = { "dotenv", { priority = 1 } },
        ["%.env.*%.example"] = { "conf", { priority = 2 } },
    },
})
vim.treesitter.language.register("bash", "dotenv")

local warned = {}
local function start_highlighting(buf)
    if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
        return
    end

    local ft = vim.bo[buf].filetype
    local lang = vim.treesitter.language.get_lang(ft)
    -- Let vimtex handle LaTeX highlighting.
    if not lang or lang == "latex" or ft == "tex" or ft == "plaintex" then
        return
    end

    -- Keep Vim syntax when the parser is not installed.
    local available, loaded = pcall(vim.treesitter.language.add, lang)
    if not available or not loaded then
        return
    end

    local ok, err = pcall(vim.treesitter.start, buf, lang)
    if not ok and not warned[lang] then
        warned[lang] = true
        vim.notify("Tree-sitter failed for " .. lang .. ": " .. tostring(err), vim.log.levels.WARN)
    end
end

local group = vim.api.nvim_create_augroup("NativeTreesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(args)
        -- Run after the other FileType handlers. Capture this buffer explicitly.
        vim.schedule(function()
            start_highlighting(args.buf)
        end)
    end,
})

vim.keymap.set("n", "<leader>ts", function()
    vim.treesitter.start()
end, { desc = "Start treesitter (injected highlighting)" })

-- Textobjects still need the plugin, but use its current API.
require("nvim-treesitter-textobjects").setup({
    move = { set_jumps = true },
})

local selections = {
    ad = "@block.outer",
    id = "@block.inner",
    af = "@function.outer",
    ["if"] = "@function.inner",
    ap = "@parameter.outer",
    ip = "@parameter.inner",
}
for key, capture in pairs(selections) do
    vim.keymap.set({ "x", "o" }, key, function()
        require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
    end, { desc = "Select " .. capture })
end

local movements = {
    goto_next_start = {
        ["]m"] = "@function.outer",
        ["]p"] = "@parameter.outer",
        ["]]"] = "@class.outer",
    },
    goto_next_end = {
        ["]M"] = "@function.outer",
        ["]P"] = "@parameter.outer",
        ["]["] = "@class.outer",
    },
    goto_previous_start = {
        ["[m"] = "@function.outer",
        ["[p"] = "@parameter.outer",
        ["[["] = "@class.outer",
    },
    goto_previous_end = {
        ["[M"] = "@function.outer",
        ["[P"] = "@parameter.outer",
        ["[]"] = "@class.outer",
    },
}
for method, mappings in pairs(movements) do
    for key, capture in pairs(mappings) do
        vim.keymap.set({ "n", "x", "o" }, key, function()
            require("nvim-treesitter-textobjects.move")[method](capture, "textobjects")
        end, { desc = method .. " " .. capture })
    end
end

vim.g.skip_ts_context_commentstring_module = true
require("ts_context_commentstring").setup({
    enable_autocmd = false,
})
-- Make built-in gc/gcc use the cursor-context commentstring (e.g. {/* */} inside JSX).
-- Falls back to the filetype's commentstring when no parser is available.
local get_option = vim.filetype.get_option
---@diagnostic disable-next-line: duplicate-set-field
vim.filetype.get_option = function(filetype, option)
    return option == "commentstring" and require("ts_context_commentstring.internal").calculate_commentstring()
        or get_option(filetype, option)
end
