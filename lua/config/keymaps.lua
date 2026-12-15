-- Neovim 0.13 Keymaps Configuration
-- Note: visual-mode maps use "x" (not "v") so they don't hijack Select mode,
-- which snippet placeholders use.

local map = vim.keymap.set

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Navigate to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Navigate to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Navigate to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Navigate to right window" })

-- Window split management
map("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" })
map("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" })
map("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

-- Buffer management (<S-h>/<S-l> cycling lives in plugins/bufferline.lua,
-- <leader>bd / <leader>ba use Snacks.bufdelete in plugins/snacks.lua)
map("n", "<leader>bD", "<cmd>bdelete!<CR>", { desc = "Force delete buffer (closes window)" })

-- Fast saving and quitting
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all" })

-- Clear search highlights and multicursors on pressing Escape
map("n", "<Esc>", function()
    vim.cmd.nohlsearch()
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear search highlight and multicursors" })
map("n", "<leader>nh", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- Visual search for highlighted selection with * and #
map("x", "*", [[y/\V<C-R>=escape(@", '/\')<CR><CR>]], { desc = "Search selection forward" })
map("x", "#", [[y?\V<C-R>=escape(@", '?\')<CR><CR>]], { desc = "Search selection backward" })

-- Move lines up and down
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("i", "<A-j>", "<Esc><cmd>m .+1<CR>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<Esc><cmd>m .-2<CR>==gi", { desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
map("x", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

-- Better visual indentation (stay in visual mode)
map("x", "<", "<gv", { desc = "Indent left and reselect" })
map("x", ">", ">gv", { desc = "Indent right and reselect" })

-- Diagnostic hover & loclist ([d / ]d / [D / ]D and [q / ]q / [Q / ]Q are built into Neovim;
-- jump.on_jump in options.lua opens the diagnostic float automatically)
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "<leader>cq", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })

-- System clipboard (clipboard=unnamedplus already syncs y/p; these are explicit variants)
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank line to system clipboard" })
map("n", "<leader>p", '"+p', { desc = "Paste from system clipboard" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste before from system clipboard" })
map("x", "<leader>p", [["_dP]], { desc = "Paste over selection without losing clipboard" })

-- Undotree (built into Neovim 0.12)
map("n", "<leader>u", function()
    vim.cmd.packadd("nvim.undotree")
    vim.cmd("Undotree")
end, { desc = "Toggle Undotree" })

-- Terminal escape
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
