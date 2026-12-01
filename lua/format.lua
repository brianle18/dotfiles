---------------------------------------------
-- FORMATTING
---------------------------------------------

local o = vim.o

-------------------------------------
-- Indentation and code formatting --
-------------------------------------
-- Copies indent from previous line
o.autoindent = true

-- wrap long lines
o.wrap = true

-- adds a tab after certain characters (like {....)
o.smartindent = true

-- When pressing the tab key, uses multiple spaces
o.expandtab = true
o.smarttab = true

-- Reduce size of tabs from 8
o.shiftwidth = 4
o.softtabstop = 4

-- Conform for formatting
require("conform").setup({
    log_level = vim.log.levels.DEBUG,
    formatters_by_ft = {
        lua = { "stylua" },
        -- sql = { "sqlfluff" },
        json = { "jq" },
        elixir = { "mix" },
        python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
        typst = { "prettypst" },
        javascript = { "biome" },
        javascriptreact = { "biome" },
        typescript = { "biome" },
        typescriptreact = { "biome" },
        ["*"] = { "injected", "trim_whitespace" }, -- enables injected-lang formatting for all filetypes
    },
    format_on_save = {
        -- I recommend these options. See :help conform.format for details.
        lsp_format = "fallback",
        timeout_ms = 10000,
    },
    quiet = true,
    formatters = {
        biome = {
            command = require("conform.util").from_node_modules("biome"),
            args = { "format", "--write", "--stdin-file-path", "$FILENAME" },
        },
        prettypst = {
            command = "prettypst",
            args = { "--use-std-in", "--use-std-out", "--style=otbs", "--file-location=-" },
        },
        stylua = {
            command = "stylua",
            args = { "--indent-type", "Spaces", "--indent-width", "4", "-" },
        },
        sqlfluff = {
            command = "sqlfluff",
            args = { "format", "-", "--dialect", "snowflake", "--ignore", "templating" },
            require_cwd = false,
            inherit = false,
        },
        mix = {
            command = "mix",
            args = { "format", "-" },
            cwd = require("conform.util").root_file({ ".envrc" }),
        },
    },
})
