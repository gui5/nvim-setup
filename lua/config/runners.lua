-- Multi-language compile / run / test / sanitizer runners in a floating terminal.
-- Keymaps are registered from plugins/build.lua.

local M = {}

local q = vim.fn.shellescape

--- Run a shell command in a floating ToggleTerm (falls back to a split terminal).
---@param cmd string
---@param cwd? string
function M.run_in_float(cmd, cwd)
    local ok, toggleterm = pcall(require, "toggleterm.terminal")
    if not ok then
        vim.cmd("botright split | terminal " .. (cwd and ("cd " .. q(cwd) .. " && ") or "") .. cmd)
        return
    end
    -- Reuse a single runner terminal: shut down the previous one before starting a new command.
    if M._term then
        pcall(function() M._term:shutdown() end)
    end
    M._term = toggleterm.Terminal:new({
        cmd = cmd,
        dir = cwd,
        direction = "float",
        close_on_exit = false,
        hidden = true,
        float_opts = { border = "rounded", winblend = 0 },
    })
    M._term:open()
end

--- Find the nearest marker file walking upward from the current buffer.
---@param markers string|string[]
---@return string? path
local function find_marker(markers)
    local buf_path = vim.api.nvim_buf_get_name(0)
    if buf_path == "" then
        return nil
    end
    return vim.fs.find(markers, { upward = true, path = vim.fs.dirname(buf_path) })[1]
end

---@return string? dir directory containing the nearest marker
local function marker_dir(markers)
    local found = find_marker(markers)
    return found and vim.fs.dirname(found) or nil
end

local function current_file()
    local file = vim.fn.expand("%:p")
    if file == "" then
        vim.notify("No file in current buffer", vim.log.levels.WARN)
        return nil
    end
    vim.cmd("silent! update")
    return file
end

local function c_compiler(ft)
    if ft == "c" then
        return vim.fn.executable("gcc") == 1 and "gcc" or "clang"
    end
    return (vim.fn.executable("g++") == 1 and "g++" or "clang++") .. " -std=c++20"
end

--- Compile a single C/C++ file and run it.
local function compile_and_run(file, ft, flags, suffix, wrapper)
    local out = vim.fn.fnamemodify(file, ":r") .. (suffix or "")
    local run = (wrapper and (wrapper .. " ") or "") .. q(out)
    return string.format("%s %s %s -o %s && %s", c_compiler(ft), flags, q(file), q(out), run)
end

-- Filetype -> function(file) returning cmd, cwd
local run_handlers = {
    c = function(file) return compile_and_run(file, "c", "-Wall -Wextra -g -O0") end,
    cpp = function(file) return compile_and_run(file, "cpp", "-Wall -Wextra -g -O0") end,
    rust = function(file)
        local cargo = find_marker("Cargo.toml")
        if cargo then
            return "cargo run --manifest-path " .. q(cargo)
        end
        local out = vim.fn.fnamemodify(file, ":r")
        return string.format("rustc --edition=2021 -g %s -o %s && %s", q(file), q(out), q(out))
    end,
    go = function(file)
        local dir = marker_dir("go.mod")
        if dir then
            return "go run .", dir
        end
        return "go run " .. q(file)
    end,
    python = function(file)
        local root = marker_dir("pyproject.toml")
        if root and vim.fn.executable("uv") == 1 then
            return "uv run " .. q(file), root
        end
        return "python3 " .. q(file)
    end,
    javascript = function(file) return "node " .. q(file) end,
    typescript = function(file)
        if vim.fn.executable("bun") == 1 then
            return "bun " .. q(file)
        elseif vim.fn.executable("tsx") == 1 then
            return "tsx " .. q(file)
        end
        return "npx --yes tsx " .. q(file)
    end,
    sh = function(file) return "bash " .. q(file) end,
    lua = function(file) return "nvim -l " .. q(file) end,
}
run_handlers.javascriptreact = run_handlers.javascript
run_handlers.typescriptreact = run_handlers.typescript
run_handlers.bash = run_handlers.sh

function M.run_file()
    local file = current_file()
    if not file then
        return
    end
    local ft = vim.bo.filetype
    local handler = run_handlers[ft]
    if not handler then
        vim.notify("No runner configured for filetype: " .. ft, vim.log.levels.WARN)
        return
    end
    M.run_in_float(handler(file))
end

--- Locate the CMake build directory containing CTest files.
---@return string?
local function ctest_dir()
    local ok, cmake = pcall(require, "cmake-tools")
    if ok then
        local dir = cmake.get_build_directory()
        dir = dir and (dir.filename or tostring(dir))
        if dir and dir ~= "" and vim.uv.fs_stat(vim.fs.joinpath(dir, "CTestTestfile.cmake")) then
            return dir
        end
    end
    local root = marker_dir("CMakeLists.txt") or vim.fn.getcwd()
    local match = vim.fs.find("CTestTestfile.cmake", { path = vim.fs.joinpath(root, "build"), limit = 1 })[1]
    return match and vim.fs.dirname(match) or nil
end

local test_handlers = {
    rust = function()
        local cargo = find_marker("Cargo.toml")
        return "cargo test" .. (cargo and (" --manifest-path " .. q(cargo)) or "") .. " -- --nocapture"
    end,
    go = function()
        return "go test -v ./...", marker_dir("go.mod")
    end,
    python = function()
        local root = marker_dir({ "pyproject.toml", "setup.py", "setup.cfg" })
        if vim.fn.executable("pytest") == 1 then
            return "pytest -v", root
        elseif root then
            return "python3 -m pytest -v", root
        end
        return "python3 -m unittest discover -v"
    end,
    javascript = function()
        return "npm test", marker_dir("package.json")
    end,
}
test_handlers.typescript = test_handlers.javascript
test_handlers.javascriptreact = test_handlers.javascript
test_handlers.typescriptreact = test_handlers.javascript

function M.run_tests()
    vim.cmd("silent! update")
    local handler = test_handlers[vim.bo.filetype]
    if handler then
        M.run_in_float(handler())
        return
    end
    -- Default: CMake CTest
    local dir = ctest_dir()
    if not dir then
        vim.notify("No CTest build directory found (build the project with CMake first)", vim.log.levels.WARN)
        return
    end
    M.run_in_float("ctest --test-dir " .. q(dir) .. " --output-on-failure")
end

function M.run_asan()
    local ft = vim.bo.filetype
    if ft ~= "c" and ft ~= "cpp" then
        vim.notify("AddressSanitizer is only for C and C++ files", vim.log.levels.WARN)
        return
    end
    local file = current_file()
    if file then
        M.run_in_float(compile_and_run(file, ft, "-fsanitize=address,undefined -fno-omit-frame-pointer -g -O1 -Wall -Wextra", "_asan"))
    end
end

function M.run_valgrind()
    local ft = vim.bo.filetype
    local is_c = ft == "c" or ft == "cpp"
    if vim.fn.executable("valgrind") == 0 then
        if vim.fn.has("mac") == 1 then
            vim.notify("Valgrind is not available on macOS. Running with AddressSanitizer instead...", vim.log.levels.INFO)
            return M.run_asan()
        end
        vim.notify("Valgrind is not installed. Install valgrind to use memory leak checking.", vim.log.levels.WARN)
        return
    end
    local vg = "valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes"
    if is_c then
        local file = current_file()
        if file then
            M.run_in_float(compile_and_run(file, ft, "-g -O0", nil, vg))
        end
        return
    end
    vim.ui.input({ prompt = "Executable for Valgrind: ", default = vim.fn.getcwd() .. "/build/", completion = "file" }, function(bin)
        if bin and bin ~= "" then
            M.run_in_float(vg .. " " .. q(bin))
        end
    end)
end

return M
