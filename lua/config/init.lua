-- Core configuration loader

-- Set leader key to space before any plugins/keymaps load
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Prepend common user binary directories to PATH (Linux, Ubuntu, macOS Homebrew, LLVM, Go, Cargo, Mason).
-- Entries are listed in priority order: earlier entries win.
local user_bins = {
    vim.fn.expand("~/.cargo/bin"),
    vim.fn.expand("~/go/bin"),
    vim.fn.expand("~/.local/bin"),
    vim.fn.expand("~/.npm-global/bin"),
    vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin"),
    "/opt/homebrew/opt/llvm/bin",
    "/usr/local/opt/llvm/bin",
    "/opt/homebrew/bin",
    "/usr/local/bin",
}
local current_path = vim.env.PATH or ""
local present = {}
for _, dir in ipairs(vim.split(current_path, ":", { plain = true, trimempty = true })) do
    present[dir] = true
end
local prefix = {}
for _, bin_dir in ipairs(user_bins) do
    if not present[bin_dir] and vim.fn.isdirectory(bin_dir) == 1 then
        table.insert(prefix, bin_dir)
        present[bin_dir] = true
    end
end
if #prefix > 0 then
    vim.env.PATH = table.concat(prefix, ":") .. (current_path ~= "" and (":" .. current_path) or "")
end

-- Load core modules
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
