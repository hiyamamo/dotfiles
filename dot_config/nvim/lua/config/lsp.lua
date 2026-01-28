local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Ruby LSP
vim.lsp.config.ruby_lsp = {
  cmd = { "ruby-lsp" },
  filetypes = { "ruby", "eruby" },
  root_markers = { "Gemfile", ".git" },
  capabilities = capabilities,
  init_options = {
    formatter = "syntax_tree",
    linters = { "rubocop" },
  },
  settings = {
    rubyLsp = {
      linters = { "rubocop" },
      formatter = "syntax_tree",
    },
  },
}

-- TypeScript LSP
vim.lsp.config.ts_ls = {
  filetypes = { "typescript", "typescriptreact", "typescript.tsx" },
  root_markers = { "package.json", "tsconfig.json", ".git" },
  capabilities = capabilities,
}

-- ESLint LSP
vim.lsp.config.eslint = {
  cmd = { "vscode-eslint-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "svelte" },
  root_markers = { ".eslintrc.js", ".eslintrc.json", ".eslintrc", "package.json" },
  capabilities = capabilities,
  settings = {
    format = false, -- prettier が担当するのでフォーマットは無効
  },
}

-- Svelte LSP
vim.lsp.config.svelte = {
  filetypes = { "svelte" },
  capabilities = capabilities,
}

-- Flow LSP
vim.lsp.config.flow = {
  cmd = { "yarn", "flow", "lsp" },
  filetypes = { "javascript", "javascriptreact" },
  root_markers = { ".flowconfig" },
  capabilities = capabilities,
}

-- Enable LSP servers
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "ruby", "eruby" },
  callback = function()
    if vim.fn.executable("ruby-lsp") == 1 then
      vim.lsp.enable("ruby_lsp")
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "typescript", "typescriptreact" },
  callback = function()
    vim.lsp.enable("ts_ls")
    -- ESLint LSP も有効化
    if vim.fn.executable("vscode-eslint-language-server") == 1 then
      vim.lsp.enable("eslint")
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "svelte",
  callback = function()
    vim.lsp.enable("svelte")
    -- ESLint LSP も有効化
    if vim.fn.executable("vscode-eslint-language-server") == 1 then
      vim.lsp.enable("eslint")
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascript", "javascriptreact" },
  callback = function()
    if vim.fn.filereadable(".flowconfig") == 1 then
      vim.lsp.enable("flow")
    end
    -- ESLint LSP も有効化
    if vim.fn.executable("vscode-eslint-language-server") == 1 then
      vim.lsp.enable("eslint")
    end
  end,
})

-- 診断表示の設定
vim.diagnostic.config({
  virtual_text = {
    prefix = '●',
    source = 'if_many',  -- 複数のソースがある場合のみ表示
  },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    source = 'always',  -- フローティングウィンドウに常にソースを表示
    border = 'rounded',
  },
})

-- 診断のサイン表示をカスタマイズ
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
})

-- 診断関連のキーマッピング
vim.keymap.set('n', '<Leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic error' })
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous diagnostic' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next diagnostic' })
vim.keymap.set('n', '<Leader>q', vim.diagnostic.setloclist, { desc = 'Set diagnostic to location list' })

-- LSP関連のキーマッピング（LSPがアタッチされたときに有効化）
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = args.buf, desc = 'Go to definition' })
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { buffer = args.buf, desc = 'Go to declaration' })
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, { buffer = args.buf, desc = 'Go to implementation' })
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = args.buf, desc = 'Show references' })
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = args.buf, desc = 'Hover documentation' })
    vim.keymap.set('n', '<Leader>rn', vim.lsp.buf.rename, { buffer = args.buf, desc = 'Rename symbol' })
    vim.keymap.set('n', '<Leader>ca', vim.lsp.buf.code_action, { buffer = args.buf, desc = 'Code action' })

    -- 保存時に自動フォーマット（Ruby LSPのみ。TypeScript等はprettierが担当）
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "ruby_lsp" then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = args.buf,
        callback = function()
          vim.lsp.buf.format({ async = false })
        end,
      })
    end
  end,
})
