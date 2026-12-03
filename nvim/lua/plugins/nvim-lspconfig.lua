-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local on_attach = function(_, bufnr)
  local function buf_set_keymap(...) vim.api.nvim_buf_set_keymap(bufnr, ...) end

  --Enable completion triggered by <c-x><c-o>
  --local function buf_set_option(...) vim.api.nvim_buf_set_option(bufnr, ...) end
  --buf_set_option('omnifunc', 'v:lua.vim.lsp.omnifunc')

  -- Mappings.
  local opts = { noremap = true, silent = true }

  -- See `:help vim.lsp.*` for documentation on any of the below functions
  buf_set_keymap('n', 'gD', '<Cmd>lua vim.lsp.buf.declaration()<CR>', opts)
  --buf_set_keymap('n', 'gd', '<Cmd>lua vim.lsp.buf.definition()<CR>', opts)
  --buf_set_keymap('n', 'grr', '<Cmd>lua vim.lsp.buf.references()<CR>', opts)
  buf_set_keymap('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', opts)
  --buf_set_keymap('n', 'K', '<Cmd>lua vim.lsp.buf.hover()<CR>', opts)
end

-- Use <CR> to jump to the reference in quickfix buffer
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function()
    vim.keymap.set('n', '<C-m>', '<CR>', { buffer = true, noremap = true })
  end,
})

local augroup_format = vim.api.nvim_create_augroup("Format", { clear = true })
local enable_format_on_save = function(_, bufnr)
  vim.api.nvim_clear_autocmds({ group = augroup_format, buffer = bufnr })
  vim.api.nvim_create_autocmd("BufWritePre", {
    group = augroup_format,
    buffer = bufnr,
    callback = function()
      vim.lsp.buf.format({ bufnr = bufnr })
    end,
  })
end

local setup_completion_item_kind = function()
  local protocol = require('vim.lsp.protocol')

  protocol.CompletionItemKind = {
    '', -- Text
    '', -- Method
    '', -- Function
    '', -- Constructor
    '', -- Field
    '', -- Variable
    '', -- Class
    'ﰮ', -- Interface
    '', -- Module
    '', -- Property
    '', -- Unit
    '', -- Value
    '', -- Enum
    '', -- Keyword
    '﬌', -- Snippet
    '', -- Color
    '', -- File
    '', -- Reference
    '', -- Folder
    '', -- EnumMember
    '', -- Constant
    '', -- Struct
    '', -- Event
    'ﬦ', -- Operator
    '', -- TypeParameter
  }
end

-- Set up completion using nvim_cmp with LSP source
local capabilities = require('cmp_nvim_lsp').default_capabilities()

local servers = {
  ts_ls = { capabilities = capabilities, on_attach = on_attach, },
  lua_ls = {
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
    settings = {
      Lua = {
        workspace = {
          -- Make the server aware of Neovim runtime files
          library = vim.api.nvim_get_runtime_file("", true),
          checkThirdParty = false
        },
      },
    },
  },
  tailwindcss = { capabilities = capabilities, on_attach = on_attach, },
  cssls = {
    capabilities = capabilities,
    on_attach = on_attach,
    settings = {
      css = {
        validate = true,
        lint = { unknownAtRules = "ignore" },
      },
    },
  },
  -- need to install manually:
  -- https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md#elixirls
  -- elixirls = {
  --   capabilities = capabilities,
  --   on_attach = on_attach,
  --   settings = {
  --     credo = { enabled = false },
  --   },
  --   flags = {
  --     debounce_text_changes = 150,
  --   },
  -- },
  gopls = { capabilities = capabilities, on_attach = on_attach, },
  purescriptls = {
    settings = {
      purescript = {
        formatter = "purs-tidy",
      },
    },
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  },
  prismals = {
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  },
  bashls = {
    settings = {
      sh = {
        formatter = "shfmt",
      },
    },
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  },

  -- Ref: https://github.com/williamboman/mason-lspconfig.nvim/issues/371#issuecomment-2018863753
  -- LSP "volar" is deprecated by nvim-lspconfig and will be removed by nvim-lspconfig v3.0.0
  -- vue_ls = {
  --   capabilities = capabilities,
  --   on_attach = on_attach,
  --   filetypes = { "vue", "javascript", "typescript", "javascriptreact", "typescriptreact" },
  --   root_dir = function()
  --     require("lspconfig").util.root_pattern(
  --       "vue.config.js",
  --       "vue.config.ts",
  --       "nuxt.config.js",
  --       "nuxt.config.ts"
  --     )
  --   end,
  --   init_options = {
  --     vue = {
  --       hybridMode = false,
  --     },
  --     typescript = {
  --       tsdk = vim.fn.getcwd() .. "/node_modules/typescript/lib",
  --     },
  --   },
  -- },

  dockerls = {
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  },
  docker_compose_language_service = {
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  },

  -- Python LSP
  -- One ty client per service (nearest pyproject.toml): every service has its own
  -- top-level `src`, so a single repo-root client resolves `src.*` to the wrong one.
  -- ty adds the client root to first-party paths; services have no .venv, so point
  -- at the cwd's .venv statically (nvim is opened at the repo root, same as ruff).
  -- Static settings avoid racing ty's startup config pull.
  ty = {
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, { 'pyproject.toml', 'uv.lock' })
      if root then on_dir(root) end
    end,
    settings = {
      ty = { configuration = { environment = { python = vim.fn.getcwd() .. '/.venv' } } },
    },
    -- Static registration puts the pull-diagnostic identifier in the public
    -- server_capabilities (see LspPullOnReload below).
    capabilities = vim.tbl_deep_extend('force', capabilities, {
      textDocument = { diagnostic = { dynamicRegistration = false } },
    }),
  },

  -- Python linter/formatter
  ruff = {
    cmd = { vim.fn.getcwd() .. "/.venv/bin/ruff", "server" },
    root_dir = vim.fs.dirname(vim.fs.find({ "pyproject.toml", ".git" }, { upward = true })[1]),
    capabilities = capabilities,
    on_attach = function(client, bufnr)
      on_attach(client, bufnr)
      enable_format_on_save(client, bufnr)
    end,
  }
}

return {
  "neovim/nvim-lspconfig", -- Quickstart configs for Nvim LSP
  config = function()
    setup_completion_item_kind()

    for server, config in pairs(servers) do
      vim.lsp.config[server] = config
      vim.lsp.enable(server)
    end

    -- `:e!` re-pulls diagnostics with the old previousResultId; ty answers
    -- "unchanged" and nvim shows nothing. Force a full pull on reload, under the
    -- server's identifier so results land in the same namespace (no duplicates).
    vim.api.nvim_create_autocmd('BufReadPost', {
      group = vim.api.nvim_create_augroup('LspPullOnReload', { clear = true }),
      callback = function(ev)
        vim.defer_fn(function()
          if not vim.api.nvim_buf_is_valid(ev.buf) then return end
          for _, c in ipairs(vim.lsp.get_clients({ bufnr = ev.buf, method = 'textDocument/diagnostic' })) do
            local provider = c.server_capabilities.diagnosticProvider
            if provider then
              c:request('textDocument/diagnostic', {
                identifier = provider.identifier,
                textDocument = vim.lsp.util.make_text_document_params(ev.buf),
              }, vim.lsp.diagnostic.on_diagnostic, ev.buf)
            end
          end
        end, 200)
      end,
    })

    vim.diagnostic.config({
      virtual_text = {
        spacing = 0,
        prefix = '●',
      },
      -- Ensures diagnostics are shown with underlines and signs (gutter icons)
      underline = true,
      signs = true,

      float = {
        source = true,      -- Or "if_many"
        border = "rounded", -- Always a good idea for aesthetics
      },

      -- Keep this if you like seeing updates while typing
      update_in_insert = true,
    })

    -- 2024-01-01 23:08:15 +0800
    -- stop using this config as it seems to cause line content shifts
    -- Diagnostic symbols in the sign column (gutter)
    -- local signs = { Error = " ", Warn = " ", Hint = "💡", Info = " " }
    -- for type, icon in pairs(signs) do
    --   local hl = "DiagnosticSign" .. type
    --   vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
    -- end

    vim.diagnostic.config({
      virtual_text = { spacing = 0, prefix = '●' },
      update_in_insert = true,
      float = {
        source = true, -- Or "if_many"
      },
    })
  end
}
