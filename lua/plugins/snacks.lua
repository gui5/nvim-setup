-- Snacks.nvim: Modern vim.ui.input / vim.ui.select and layout-preserving buffer delete

return {
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        opts = {
            input = { enabled = true },
            picker = {
                enabled = true,
                ui_select = true,
            },
        },
        keys = {
            { "<leader>bd", function() Snacks.bufdelete() end, desc = "Buffer: Delete (keep window)" },
            { "<leader>ba", function() Snacks.bufdelete.other() end, desc = "Buffer: Delete all other buffers" },
        },
    },
}
