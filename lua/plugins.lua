-------------------
-- PACKER INSTALLS --
---------------------

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end

vim.opt.rtp:prepend(lazypath)

-- TODO migrate specs to individual files
require("lazy").setup({
    -- Colourscheme
    "sainnhe/gruvbox-material",
    "folke/tokyonight.nvim",
    "norcalli/nvim-colorizer.lua",

    -- Line themes,
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
    },

    -- Telescope,
    { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
    { "nvim-telescope/telescope-ui-select.nvim", dependencies = { "nvim-telescope/telescope.nvim" } },

    -- Easy-align,
    "junegunn/vim-easy-align",

    -- Git tools,
    "tpope/vim-fugitive",
    "airblade/vim-gitgutter",
    {
        -- Pulled in as a gitgraph dependency, specified here to set default_args.
        -- lazy.nvim merges both specs by repo name.
        "sindrets/diffview.nvim",
        opts = {
            default_args = {
                -- Hide untracked files in the working-tree diff.
                DiffviewOpen = { "-uno" },
            },
        },
    },
    {
        "isakbm/gitgraph.nvim",
        dependencies = { "sindrets/diffview.nvim" },
        -- The plugin registers no user command, so a key is the only entry point.
        -- Not <leader>gl, which mappings.lua already takes for :diffget LOCAL.
        keys = {
            {
                "<leader>gg",
                function()
                    require("gitgraph").draw({}, { all = true, max_count = 5000 })
                end,
                desc = "GitGraph - Draw",
            },
        },
        ---@type I.GGConfig
        opts = {
            hooks = {
                -- Check diff of a commit
                on_select_commit = function(commit)
                    vim.notify("DiffviewOpen " .. commit.hash .. "^!")
                    vim.cmd(":DiffviewOpen " .. commit.hash .. "^!")
                end,
                -- Check diff from commit a -> commit b
                on_select_range_commit = function(from, to)
                    vim.notify("DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
                    vim.cmd(":DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
                end,
            },
        },
    },

    -- Diff tool,
    "will133/vim-dirdiff",

    -- commenting <,>Commentary,
    -- \cc,
    "tpope/vim-commentary",
    "preservim/nerdcommenter",
    -- gcc (used for embedded languages),
    "JoosepAlviste/nvim-ts-context-commentstring",
    "numToStr/Comment.nvim",

    -- Highlighting commentary
    {
        "folke/todo-comments.nvim",
        dependencies = { { "nvim-lua/plenary.nvim" } },
        opts = {},
    },

    -- Changing surronding using c<OLD><NEW>
    -- Autoclose
    -- Rainbow closing
    "tpope/vim-surround",
    "Raimondi/delimitMate",
    "HiPhish/rainbow-delimiters.nvim",

    -- Latex support
    "lervag/vimtex",

    -- Live Typst preview in the browser
    {
        "chomosuke/typst-preview.nvim",
        ft = "typst",
        version = "1.*",
        opts = {},
    },

    -- File viewer
    {
        "nvim-tree/nvim-tree.lua",
        version = "*",
        lazy = false,
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            require("nvim-tree").setup({})
        end,
    },

    -- Alternative (ranger style)
    {
        "stevearc/oil.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
    },

    -- Markdown renderer
    {
        "ellisonleao/glow.nvim",
        config = function()
            require("glow").setup()
        end,
    },
    {
        "iamcco/markdown-preview.nvim",
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        build = "cd app && npm install --no-package-lock --no-save",
        init = function()
            vim.g.mkdp_filetypes = { "markdown" }
        end,
        ft = { "markdown" },
    },
    {
        "kevalin/mermaid.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("mermaid").setup()

            -- Install the Tree-sitter parser:
            -- :TSInstall mermaid
        end,
    },

    -- LSP stuff
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
        branch = "main",
    },
    -- { "neoclide/coc.nvim", branch = "release" },
    -- { "elixir-lsp/coc-elixir", run = "yarn install && yarn prepack" },
    -- "nvim-treesitter/playground",
    {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
    },
    { "m-novikov/tree-sitter-sql" },
    {
        "neovim/nvim-lspconfig",
        lazy = {
            inlay_hints = { enabled = false },
        },
    },

    -- Linter
    {
        "mfussenegger/nvim-lint",
        event = {
            "BufReadPre",
            "BufNewFile",
        },
    },

    -- Diagnostics into lines
    {
        "https://git.sr.ht/~whynothugo/lsp_lines.nvim",
        config = function()
            require("lsp_lines").setup()
        end,
    },

    -- Formatters
    "nvimtools/none-ls.nvim",
    "MunifTanjim/prettier.nvim",
    "stevearc/conform.nvim",

    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        dependencies = "nvim-treesitter/nvim-treesitter",
    },

    -- cmp framework for auto-completion support
    { "hrsh7th/nvim-cmp" },

    -- install different completion source
    { "hrsh7th/cmp-nvim-lsp" },
    { "hrsh7th/cmp-buffer" },
    { "hrsh7th/cmp-path" },
    { "hrsh7th/cmp-omni" },
    { "hrsh7th/cmp-cmdline" },

    -- snippets
    { "L3MON4D3/LuaSnip", run = "make install_jsregexp" },
    { "saadparwaiz1/cmp_luasnip" },

    -- Bracketing
    { "tpope/vim-unimpaired" },

    -- Copilot
    { "github/copilot.vim" },

    -- Image viewing (Kitty graphics protocol -- works in Ghostty)
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        ---@type snacks.Config
        opts = {
            image = {
                enabled = true,
                doc = {
                    -- inline images in markdown/html/etc
                    enabled = true,
                    inline = true,
                    float = true,
                    max_width = 80,
                    max_height = 40,
                },
            },
        },
    },

    -- Claude Code integration
    {
        "coder/claudecode.nvim",
        dependencies = { "folke/snacks.nvim" },
        config = true,
        cmd = {
            "ClaudeCode",
            "ClaudeCodeFocus",
            "ClaudeCodeSelectModel",
            "ClaudeCodeAdd",
            "ClaudeCodeSend",
            "ClaudeCodeTreeAdd",
            "ClaudeCodeStatus",
            "ClaudeCodeStart",
            "ClaudeCodeStop",
            "ClaudeCodeOpen",
            "ClaudeCodeClose",
            "ClaudeCodeDiffAccept",
            "ClaudeCodeDiffDeny",
            "ClaudeCodeCloseAllDiffs",
        },
        keys = {
            { "<leader>a", nil, desc = "AI/Claude Code" },
            { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
            { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
            { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
            { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
            { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
            { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
            { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
            {
                "<leader>as",
                "<cmd>ClaudeCodeTreeAdd<cr>",
                desc = "Add file",
                ft = { "NvimTree", "neo-tree", "oil" },
            },
            { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
            { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
        },
    },

    -- Markdown rendering
    {
        "MeanderingProgrammer/render-markdown.nvim",
        opts = {
            file_types = { "markdown" },
        },
        ft = { "markdown" },
    },

    -- Trailing whitespace
    {
        "lukoshkin/highlight-whitespace",
        config = function()
            require("highlight-whitespace").setup({
                tws = "\\s\\+$",
                palette = {
                    markdown = { tws = "RosyBrown" },
                    other = { tws = "PaleVioletRed" },
                },
            })
        end,
    },

    -- Obsidian
    --{
        --"epwalsh/obsidian.nvim",
        --dependencies = {
            --"nvim-lua/plenary.nvim",
        --},
        --config = function()
            --require("obsidian").setup({
                --dir = "~/Documents/Rejected Items/",
                --daily_notes = {
                    --folder = "Daily",
                --},
            --})
        --end,
    --},

    -- Undo
    "mbbill/undotree",

    -- Alternative searching
    "jremmen/vim-ripgrep",

    -- Debugging
    {
        "rcarriga/nvim-notify",
        config = function()
            vim.notify = require("notify")
            vim.notify.setup({
                background_colour = "#000000",
            })
        end,
    },

    -- Command line
    {
        "folke/noice.nvim",
        dependencies = {
            "MunifTanjim/nui.nvim",
            "rcarriga/nvim-notify",
        },
        opts = {
            lsp = {
                -- Show LSP progress in the bottom-right corner (filtered to ty via routes below)
                progress = { enabled = true },
                override = {
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                },
            },
            routes = {
                -- Only show progress messages from ty; hide ruff, Copilot, etc.
                {
                    filter = {
                        event = "lsp",
                        kind = "progress",
                        cond = function(message)
                            local client = vim.tbl_get(message.opts, "progress", "client")
                            return client ~= "ty"
                        end,
                    },
                    opts = { skip = true },
                },
            },
            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                inc_rename = false,
                lsp_doc_border = false,
            },
        },
    },

    -----------------------
    -- LANGUAGE-SPECIFIC --
    -----------------------
    -- Graphiql codegen
    {
        "Equilibris/nx.nvim",
        dependencies = {
            "nvim-telescope/telescope.nvim",
        },
    },

    -- CSV
    {
        "hat0uma/csvview.nvim",
        ft = { "csv", "tsv" },
        ---@module "csvview"
        ---@type CsvView.Options
        opts = {
            parser = { comments = { "#", "//" } },
            -- Excel-like navigation. All buffer-local to an active csvview, and
            -- all count-aware -- 5<Tab> moves five fields, 3<CR> three rows.
            keymaps = {
                -- Field text objects: dif, cif, yaf, vif ...
                textobject_field_inner = { "if", mode = { "o", "x" } },
                textobject_field_outer = { "af", mode = { "o", "x" } },
                -- Horizontal, cursor landing on the field end.
                jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
                jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
                -- Vertical, staying in the current column.
                jump_next_row = { "<Enter>", mode = { "n", "v" } },
                jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
            },
        },
    },

    -- SQL
    { "tpope/vim-dadbod", lazy = false },
    {
        "kristijanhusak/vim-dadbod-ui",
        dependencies = {
            { "tpope/vim-dadbod", lazy = false },
            { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = false }, -- Optional },
        },
    },
    { "vim-scripts/dbext.vim" },

    -- Elixir objects and formatting
    -- something wrong here
    -- { "kana/vim-textobj-user", init = function() end },
    -- { "andyl/vim-textobj-elixir" },
    { "elixir-editors/vim-elixir" },
    { "sodapopcan/vim-mixer", lazy = false, dependencies = "elixir-editors/vim-elixir" },
    {
        "mhinz/vim-mix-format",
        lazy = false,
    },

    -- MCP Hub
    {
        "ravitemer/mcphub.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        build = "npm install -g mcp-hub@latest", -- Installs `mcp-hub` node binary globally
        config = function()
            require("mcphub").setup()
        end,
    },
})
