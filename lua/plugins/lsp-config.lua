return {
    {
        "williamboman/mason.nvim",
        config = function()
            -- setup mason with default properties
            require("mason").setup()

            -- install the formatters and linters we use, mason-lspconfig only installs language servers
            local registry = require("mason-registry")
            registry.refresh(function()
                for _, name in ipairs({ "stylua", "prettier", "eslint_d", "shfmt", "shellcheck" }) do
                    local package = registry.get_package(name)
                    if not package:is_installed() and not package:is_installing() then
                        package:install()
                    end
                end
            end)
        end,
    },
    -- mason lsp config utilizes mason to automatically ensure lsp servers you want installed are installed
    {
        "williamboman/mason-lspconfig.nvim",
        config = function()
            -- ensure that the language servers we use are installed, they are also enabled automatically
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "jdtls",
                    "ts_ls", -- javascript and typescript
                    "html",
                    "cssls",
                    "jsonls",
                    "yamlls", -- yaml and kubernetes manifests
                    "helm_ls",
                    "dockerls",
                    "docker_compose_language_service",
                    "bashls",
                    "rust_analyzer",
                },
                -- jdtls is started by config/jdtls.lua, enabling it here too would start a second server
                automatic_enable = { exclude = { "jdtls" } },
            })
        end,
    },
    -- mason nvim dap utilizes mason to automatically ensure debug adapters you want installed are installed, mason-lspconfig will not automatically install debug adapters for us
    {
        "jay-babu/mason-nvim-dap.nvim",
        config = function()
            -- ensure the java debug adapter and test runner are installed, these are the adapter names and not the mason package names
            require("mason-nvim-dap").setup({
                ensure_installed = { "javadbg", "javatest" },
            })
        end,
    },
    -- utility plugin for configuring the java language server for us
    {
        "mfussenegger/nvim-jdtls",
        dependencies = {
            "mfussenegger/nvim-dap",
        },
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            -- schemas for package.json, tsconfig.json and other well known json files
            "b0o/SchemaStore.nvim",
        },
        config = function()
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            vim.filetype.add({
                extension = {
                    properties = "jproperties",
                },
                filename = {
                    ["compose.yaml"] = "yaml.docker-compose",
                    ["compose.yml"] = "yaml.docker-compose",
                    ["docker-compose.yaml"] = "yaml.docker-compose",
                    ["docker-compose.yml"] = "yaml.docker-compose",
                },
                pattern = {
                    -- helm charts, recognised by the Chart.yaml in a parent directory
                    [".*/templates/.*%.ya?ml"] = function(path)
                        return vim.fs.root(path, "Chart.yaml") and "helm" or nil
                    end,
                    [".*/templates/.*%.tpl"] = "helm",
                    [".*/values.*%.ya?ml"] = function(path)
                        return vim.fs.root(path, "Chart.yaml") and "yaml.helm-values" or nil
                    end,
                },
            })

            -- settings shared by every language server
            vim.lsp.config("*", { capabilities = capabilities })

            vim.lsp.config("jsonls", {
                settings = {
                    json = {
                        schemas = require("schemastore").json.schemas(),
                        validate = { enable = true },
                    },
                },
            })

            -- use the kubernetes schema for every yaml file that looks like a manifest, whatever it is called
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("kubernetes_schema", { clear = true }),
                callback = function(ev)
                    local client = vim.lsp.get_client_by_id(ev.data.client_id)
                    if not client or client.name ~= "yamlls" then
                        return
                    end
                    local text = "\n" .. table.concat(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false), "\n")
                    -- kustomization files have their own schema
                    if not (text:find("\napiVersion:") and text:find("\nkind:")) or text:find("kustomize.config.k8s.io", 1, true) then
                        return
                    end
                    local yaml = client.settings.yaml or {}
                    yaml.schemas = yaml.schemas or {}
                    yaml.schemas.kubernetes = yaml.schemas.kubernetes or {}
                    table.insert(yaml.schemas.kubernetes, vim.uri_from_bufnr(ev.buf))
                    client.settings.yaml = yaml
                    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
                end,
            })

            -- Set vim motion for <Space> + c + h to show code documentation about the code the cursor is currently over if available
            vim.keymap.set("n", "<leader>ch", vim.lsp.buf.hover, { desc = "[C]ode [H]over Documentation" })
            -- Set vim motion for <Space> + c + d to go where the code/variable under the cursor was defined
            vim.keymap.set("n", "<leader>cd", vim.lsp.buf.definition, { desc = "[C]ode Goto [D]efinition" })
            -- Set vim motion for <Space> + c + a for display code action suggestions for code diagnostics in both normal and visual mode
            vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "[C]ode [A]ctions" })
            -- Set vim motion for <Space> + c + r to display references to the code under the cursor
            vim.keymap.set(
                "n",
                "<leader>cr",
                require("telescope.builtin").lsp_references,
                { desc = "[C]ode Goto [R]eferences" }
            )
            -- Set vim motion for <Space> + c + i to display implementations to the code under the cursor
            vim.keymap.set(
                "n",
                "<leader>ci",
                require("telescope.builtin").lsp_implementations,
                { desc = "[C]ode Goto [I]mplementations" }
            )
            -- Set a vim motion for <Space> + c + <Shift>R to smartly rename the code under the cursor
            vim.keymap.set("n", "<leader>cR", vim.lsp.buf.rename, { desc = "[C]ode [R]ename" })
            -- Set a vim motion for <Space> + c + <Shift>D to go to where the code/object was declared in the project (class file)
            vim.keymap.set("n", "<leader>cD", vim.lsp.buf.declaration, { desc = "[C]ode Goto [D]eclaration" })
        end,
    },
}
