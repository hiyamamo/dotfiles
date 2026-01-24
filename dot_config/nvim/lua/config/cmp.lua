local cmp = require'cmp'

cmp.setup({
  snippet = {
    expand = function(args)
      require('luasnip').lsp_expand(args.body) -- LuaSnip を使用
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-n>"] = cmp.mapping.select_next_item(), -- 次の候補を選択
    ["<C-p>"] = cmp.mapping.select_prev_item(), -- 前の候補を選択
    ["<C-y>"] = cmp.mapping.confirm({ select = true }), -- 確定
    ["<C-Space>"] = cmp.mapping.complete(), -- 補完を手動で呼び出し
    ["<Tab>"] = cmp.mapping.confirm({ select = true }), -- Tabで確定
    ["<CR>"] = cmp.mapping.confirm({ select = true }), -- Enterで確定
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" }, -- LSP補完
    { name = "luasnip" }, -- スニペット
    {
      name = "buffer", -- ← ここだけ拡張
      option = {
        get_bufnrs = function()
          return vim.api.nvim_list_bufs()
        end
      }
    },
    { name = "path" },
  })
})

-- コマンドライン補完の設定
cmp.setup.cmdline("/", {
  mapping = cmp.mapping.preset.cmdline(),
  sources = {
    { name = "buffer" }
  }
})

cmp.setup.cmdline(":", {
  mapping = cmp.mapping.preset.cmdline({
    -- 補完が出ていれば候補選択、出ていなければ履歴検索
    ["<C-n>"] = { c = function()
      if cmp.visible() then
        cmp.select_next_item()
      else
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Down>", true, true, true), "n", false)
      end
    end },
    ["<C-p>"] = { c = function()
      if cmp.visible() then
        cmp.select_prev_item()
      else
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Up>", true, true, true), "n", false)
      end
    end },
  }),
  sources = cmp.config.sources({
    { name = "path" }
  }, {
    { name = "cmdline" }
  })
})
