-- Neovim 0.13 Options Configuration

local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Tabs & Indentation (standard 4 spaces for C/C++)
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true
opt.shiftround = true

-- Search settings
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- Appearance & UI
opt.termguicolors = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.scrolloffpad = 1
opt.sidescrolloff = 8
opt.wrap = false
opt.showmode = false -- Lualine will handle mode display
opt.pumheight = 10
opt.pumblend = 10
opt.winblend = 0
opt.winborder = "rounded"
opt.fillchars = { eob = " " }

-- Splits behavior
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"

-- Ask to save instead of failing on :q with unsaved changes
opt.confirm = true

-- Folding (Treesitter-powered; see plugins/treesitter.lua). Start with everything open.
opt.foldmethod = "expr"
opt.foldexpr = vim.treesitter.foldexpr
opt.foldtext = ""
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Undo & Backup
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false

-- Performance & Timing
opt.updatetime = 200
opt.timeoutlen = 300

-- Mouse
opt.mouse = "a"

-- Clipboard: sync with the system clipboard. Scheduled so the provider lookup doesn't slow startup.
-- Neovim 0.10+ falls back to OSC 52 automatically over SSH when no clipboard tool is available.
vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)

-- Completion options
opt.completeopt = { "menu", "menuone", "noselect" }

-- Neovim 0.13 Modern Diagnostics Configuration
vim.diagnostic.config({
    virtual_text = {
        prefix = "●",
        spacing = 2,
    },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "✘",
            [vim.diagnostic.severity.WARN] = "▲",
            [vim.diagnostic.severity.INFO] = "ℹ",
            [vim.diagnostic.severity.HINT] = "󰌶",
        },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    jump = {
        on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
        end,
    },
    float = {
        border = "rounded",
        source = "if_many",
        header = "",
        prefix = "",
    },
})

-- Enable Neovim's redesigned message & cmdline UI (ui2)
pcall(function()
    require("vim._core.ui2").enable()
end)

-- Disable unused legacy remote providers (all plugins in this setup use native Lua)
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

