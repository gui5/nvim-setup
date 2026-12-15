-- LSP Configuration for C/C++, Web (React/TS/JS), Python, Go, Lua, Markdown, Shell, JSON/YAML/TOML
-- Neovim 0.13 native vim.lsp.config API.
--
-- Server defaults (cmd, filetypes, root markers) come from nvim-lspconfig's lsp/*.lua files;
-- this file only *extends* them with settings. LSP capabilities are injected globally by
-- blink.cmp, and servers/tools are installed by mason-tool-installer (see below).

-- Servers to enable (rust-analyzer is managed by rustaceanvim)
local servers = {
    "clangd",
    "neocmake",
    "ts_ls",
    "tailwindcss",
    "html",
    "cssls",
    "eslint",
    "emmet_language_server",
    "pyright",
    "ruff",
    "gopls",
    "lua_ls",
    "marksman",
    "bashls",
    "jsonls",
    "yamlls",
    "taplo",
}

-- Mason package names to install (LSPs, formatters, linters, debug adapters).
-- clangd / clang-format come from the system LLVM toolchain (see setup.sh).
local mason_tools = {
    -- LSP servers
    "lua-language-server",
    "typescript-language-server",
    "tailwindcss-language-server",
    "html-lsp",
    "css-lsp",
    "eslint-lsp",
    "emmet-language-server",
    "pyright",
    "ruff",
    "gopls",
    "bash-language-server",
    "marksman",
    "neocmakelsp",
    "json-lsp",
    "yaml-language-server",
    "taplo",
    -- Formatters & linters
    "stylua",
    "prettierd",
    "shfmt",
    "shellcheck",
    "gofumpt",
    "goimports",
    "gersemi",
    "tree-sitter-cli",
    -- Debug adapters
    "debugpy",
    "delve",
    "codelldb",
}

local inlay_hints_ts = {
    includeInlayEnumMemberValueHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
    includeInlayFunctionParameterTypeHints = true,
    includeInlayParameterNameHints = "all",
    includeInlayParameterNameHintsWhenArgumentMatchesName = false,
    includeInlayPropertyDeclarationTypeHints = true,
    includeInlayVariableTypeHints = true,
}

return {
    {
        "mason-org/mason.nvim",
        cmd = "Mason",
        build = ":MasonUpdate",
        opts = {
            ui = {
                border = "rounded",
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },

    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "mason-org/mason.nvim" },
        event = "VeryLazy",
        cmd = {
            "MasonToolsInstall",
            "MasonToolsInstallSync",
            "MasonToolsUpdate",
            "MasonToolsUpdateSync",
            "MasonToolsClean",
        },
        opts = {
            ensure_installed = mason_tools,
            run_on_start = true,
            start_delay = 3000,
        },
        config = function(_, opts)
            require("mason-tool-installer").setup(opts)
            -- VeryLazy fires after VimEnter, so the plugin's own VimEnter trigger is missed.
            -- Skip deferred auto-install in headless mode so MasonToolsInstallSync runs cleanly.
            if #vim.api.nvim_list_uis() > 0 then
                vim.defer_fn(function()
                    vim.cmd("MasonToolsInstall")
                end, opts.start_delay)
            end
        end,
    },

    -- Lua LSP knowledge of the Neovim runtime & plugins (replaces indexing every runtime file)
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
                { path = "snacks.nvim", words = { "Snacks" } },
            },
        },
    },

    -- JSON / YAML schemas for jsonls and yamlls
    { "b0o/SchemaStore.nvim", lazy = true, version = false },

    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "mason-org/mason.nvim",
            "p00f/clangd_extensions.nvim",
        },
        config = function()
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
                callback = function(args)
                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    local bufnr = args.buf
                    if not client then
                        return
                    end

                    local map = function(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buf = bufnr, desc = "LSP: " .. desc })
                    end

                    -- Neovim 0.11+ already provides: K (hover, styled by winborder="rounded"),
                    -- grn (rename), gra (code action), grr (references), gri (implementation),
                    -- grt (type definition), gO (symbols), <C-s> in insert mode (signature help).
                    -- Only add what's missing or custom leader shortcuts.
                    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
                    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
                    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
                    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")

                    if client:supports_method("textDocument/inlayHint") then
                        map("n", "<leader>ti", function()
                            local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
                            vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
                            vim.notify("Inlay hints " .. (enabled and "disabled" or "enabled"))
                        end, "Toggle inlay hints")
                    end

                    -- Let Pyright own hover in Python buffers
                    if client.name == "ruff" then
                        client.server_capabilities.hoverProvider = false
                    end

                    if client.name == "clangd" then
                        map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<CR>", "Switch between Source and Header")
                        map("n", "<leader>cH", "<cmd>ClangdTypeHierarchy<CR>", "Clangd Type Hierarchy")
                        map("n", "<leader>cM", "<cmd>ClangdMemoryUsage<CR>", "Clangd Memory Usage")
                        map("n", "<leader>cA", "<cmd>ClangdAST<CR>", "Clangd AST View")
                        map("n", "<leader>ci", "<cmd>ClangdSymbolInfo<CR>", "Clangd Symbol Info")
                    end
                end,
            })

            require("clangd_extensions").setup({
                ast = {
                    role_icons = {
                        type = "",
                        declaration = "",
                        expression = "",
                        specifier = "",
                        statement = "",
                        ["template argument"] = "",
                    },
                    kind_icons = {
                        Compound = "",
                        Recovery = "",
                        TranslationUnit = "",
                        PackExpansion = "",
                        TemplateTypeParm = "",
                        TemplateTemplateParm = "",
                        TemplateParamObject = "",
                    },
                },
                memory_usage = { border = "rounded" },
                symbol_info = { border = "rounded" },
            })

            -- C & C++
            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=llvm",
                },
                init_options = {
                    usePlaceholders = true,
                    completeUnimported = true,
                    clangdFileStatus = true,
                },
            })

            -- CMake
            vim.lsp.config("neocmake", {
                init_options = {
                    format = { enable = true },
                    scan_cmake_in_package = true,
                },
            })

            -- TypeScript / JavaScript / React
            vim.lsp.config("ts_ls", {
                settings = {
                    javascript = { inlayHints = inlay_hints_ts },
                    typescript = { inlayHints = inlay_hints_ts },
                },
            })

            -- Python
            vim.lsp.config("pyright", {
                settings = {
                    python = {
                        analysis = {
                            autoSearchPaths = true,
                            diagnosticMode = "openFilesOnly",
                            useLibraryCodeForTypes = true,
                            typeCheckingMode = "basic",
                        },
                    },
                },
            })

            -- Go
            vim.lsp.config("gopls", {
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                            shadow = true,
                            nilness = true,
                            unusedwrite = true,
                            useany = true,
                            unusedvariable = true,
                        },
                        staticcheck = true,
                        completeUnimported = true,
                        usePlaceholders = true,
                        hints = {
                            assignVariableTypes = true,
                            compositeLiteralFields = true,
                            compositeLiteralTypes = true,
                            constantValues = true,
                            functionTypeParameters = true,
                            parameterNames = true,
                            rangeVariableTypes = true,
                        },
                    },
                },
            })

            -- Lua (runtime/plugin libraries are provided on demand by lazydev.nvim)
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        workspace = { checkThirdParty = false },
                        telemetry = { enable = false },
                        hint = { enable = true },
                    },
                },
            })

            -- JSON / YAML with SchemaStore
            vim.lsp.config("jsonls", {
                before_init = function(_, config)
                    config.settings = config.settings or {}
                    config.settings.json = vim.tbl_deep_extend("force", config.settings.json or {}, {
                        schemas = require("schemastore").json.schemas(),
                        validate = { enable = true },
                    })
                end,
            })
            vim.lsp.config("yamlls", {
                before_init = function(_, config)
                    config.settings = config.settings or {}
                    config.settings.yaml = vim.tbl_deep_extend("force", config.settings.yaml or {}, {
                        schemaStore = { enable = false, url = "" },
                        schemas = require("schemastore").yaml.schemas(),
                    })
                end,
            })

            vim.lsp.enable(servers)
        end,
    },
}
