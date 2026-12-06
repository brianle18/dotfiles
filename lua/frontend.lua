-- Some frontend specific plugins

-- nx actions for codegen
require("nx").setup({
    nx_cmd_root = "pnpm nx",
    command_runner = require("nx.command-runners").terminal_cmd(),
    form_renderer = require("nx.form-renderers").telescope(),
    read_init = true,
})
vim.keymap.set("n", "<leader>nx", "<cmd>Telescope nx actions<CR>", { desc = "Run nx actions (Telescope)" })

