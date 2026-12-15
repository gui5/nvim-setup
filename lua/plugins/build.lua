-- Build System Integration, CMake Tools, Multi-Language Runners (Floating Terminal)

local is_mac = vim.fn.has("mac") == 1

return {
    {
        "Civitasv/cmake-tools.nvim",
        ft = { "c", "cpp", "cmake" },
        cmd = {
            "CMakeGenerate",
            "CMakeBuild",
            "CMakeRun",
            "CMakeRunTest",
            "CMakeDebug",
            "CMakeSelectLaunchTarget",
            "CMakeSelectBuildTarget",
            "CMakeSelectBuildType",
            "CMakeSelectKit",
            "CMakeStop",
            "CMakeOpen",
            "CMakeClose",
            "CMakeInstall",
            "CMakeClean",
        },
        dependencies = {
            "nvim-lua/plenary.nvim",
            "akinsho/toggleterm.nvim",
        },
        keys = {
            { "<leader>cg", "<cmd>CMakeGenerate<CR>", desc = "CMake: Generate" },
            { "<leader>cb", "<cmd>CMakeBuild<CR>", desc = "CMake: Build" },
            { "<leader>cR", "<cmd>CMakeRun<CR>", desc = "CMake: Run (Floating Terminal)" },
            { "<leader>cD", "<cmd>CMakeDebug<CR>", desc = "CMake: Debug (DAP)" },
            { "<leader>ct", "<cmd>CMakeSelectLaunchTarget<CR>", desc = "CMake: Select Launch Target" },
            { "<leader>cT", "<cmd>CMakeSelectBuildTarget<CR>", desc = "CMake: Select Build Target" },
            { "<leader>cy", "<cmd>CMakeSelectBuildType<CR>", desc = "CMake: Select Build Type" },
            { "<leader>ck", "<cmd>CMakeSelectKit<CR>", desc = "CMake: Select Kit" },
            { "<leader>cS", "<cmd>CMakeStop<CR>", desc = "CMake: Stop Current Task" },
            { "<leader>co", "<cmd>CMakeOpen<CR>", desc = "CMake: Open Console" },
        },
        opts = {
            cmake_command = "cmake",
            cmake_regenerate_on_save = false,
            cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
            cmake_build_directory = "build/${variant:buildType}",
            cmake_soft_link_compile_commands = true,
            cmake_compile_commands_from_lsp = true,
            cmake_variants_message = {
                short = { show = true },
                long = { show = true, max_length = 40 },
            },
            -- macOS has no gdb: use lldb-dap there (adapters are defined in plugins/dap.lua)
            cmake_dap_configuration = is_mac and {
                name = "CMake Debug (LLDB)",
                type = "lldb",
                request = "launch",
                stopOnEntry = false,
                runInTerminal = false,
            } or {
                name = "CMake Debug (GDB)",
                type = "gdb",
                request = "launch",
                stopAtBeginningOfMainSubprogram = false,
            },
            cmake_executor = {
                name = "quickfix",
                opts = {
                    show = "always",
                    position = "belowright",
                    size = 10,
                    encoding = "utf-8",
                    auto_close_when_success = false,
                },
            },
            cmake_runner = {
                name = "toggleterm",
                opts = {
                    direction = "float",
                    close_on_exit = false,
                    auto_scroll = true,
                    singleton = true,
                },
            },
        },
    },

    -- Multi-language compile / run / test runners (implementation in lua/config/runners.lua)
    {
        "akinsho/toggleterm.nvim",
        keys = {
            { "<leader>rc", function() require("config.runners").run_file() end, desc = "Run: Execute current file (Float)" },
            { "<leader>rt", function() require("config.runners").run_tests() end, desc = "Run: Run test suite (Float)" },
            { "<leader>ra", function() require("config.runners").run_asan() end, desc = "Run: Compile & run with ASan (Float)" },
            { "<leader>rv", function() require("config.runners").run_valgrind() end, desc = "Run: Check memory leaks with Valgrind (Float)" },
            { "<leader>rm", "<cmd>make<CR>", desc = "Run: Execute Make" },
        },
    },
}
