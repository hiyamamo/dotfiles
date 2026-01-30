-- init.lua

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Leader キー設定
vim.g.mapleader = ' '

-- 基本設定
vim.opt.number = true       -- 行番号を表示
vim.opt.showmatch = true    -- 対応する括弧をハイライト
vim.opt.ignorecase = true   -- 大文字小文字を区別しない
vim.opt.smartcase = true    -- 検索時に大文字が含まれていれば区別
vim.opt.hlsearch = true     -- 検索結果をハイライト
vim.opt.incsearch = true    -- インクリメンタル検索
vim.opt.expandtab = true    -- タブをスペースに変換
vim.opt.shiftwidth = 2      -- インデント幅
vim.opt.tabstop = 2         -- タブの幅
vim.opt.smartindent = false  -- スマートインデント
vim.opt.autoindent = true
vim.opt.wrap = false        -- 行の折り返しを無効
vim.opt.cursorline = true   -- カーソル行をハイライト
vim.opt.termguicolors = true -- True color を有効化
vim.opt.list = true         -- 不可視文字を表示
vim.opt.listchars = { eol = '¬', tab = '▸ ', trail = '.' }
vim.opt.clipboard = "unnamedplus" -- クリップボードを共有

-- WSL クリップボード設定
if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
      ["*"] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    },
    cache_enabled = 0,
  }
end
vim.opt.scrolloff = 5       -- カーソル周りの余白
vim.opt.foldenable = false
vim.opt.foldlevel = 1
vim.opt.foldmethod = "indent"
vim.opt.foldnestmax = 4
vim.opt.regexpengine = 0


-- キーマッピング
vim.api.nvim_set_keymap('n', '<Leader>w', ':w<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<Leader><Space>', ':nohlsearch<CR>', { noremap = true, silent = true })
-- <Leader>n, <Leader>j は nvim-tree の keys で定義
vim.api.nvim_set_keymap('n', '<Leader>f', ':Telescope find_files<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<Leader>g', ':Telescope live_grep<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>m', function()
  require('telescope.builtin').oldfiles()
end, { noremap = true, silent = true })

-- LSP フォーマット
vim.keymap.set('n', '<Leader>F', function()
  vim.lsp.buf.format({ async = true })
end, { noremap = true, silent = true, desc = 'Format with LSP' })

-- 現在開いているファイルの相対パスをクリップボードにコピー
vim.keymap.set('n', '<Leader>cp', function()
  local filepath = vim.fn.expand('%:.')
  vim.fn.setreg('+', filepath)
  print('Copied to clipboard: ' .. filepath)
end, { noremap = true, silent = false, desc = 'Copy relative path to clipboard' })


-- Lazy.nvim セットアップ
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "vim-ruby/vim-ruby",
    ft = { "ruby", "eruby" }
  },
  {
    "tpope/vim-endwise",
    ft = { "ruby", "eruby" }
  },

  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      treesitter.setup()

      -- パーサーをインストール（非同期、既にあればスキップ）
      local parsers = { "ruby", "embedded_template", "html", "javascript", "typescript", "tsx", "css", "lua", "toml" }
      treesitter.install(parsers)

      -- highlight と indent を有効化
      local highlight_disabled = { yaml = true }
      local indent_disabled = { ruby = true }
      -- filetype → パーサー名のマッピング（一致しないもののみ）
      local ft_to_parser = { typescriptreact = "tsx", javascriptreact = "jsx" }
      -- autocmd 用の filetype パターン（パーサー名 + 追加 filetype）
      local ft_patterns = vim.list_extend(vim.deepcopy(parsers), { "typescriptreact", "javascriptreact" })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = ft_patterns,
        callback = function()
          local ft = vim.bo.filetype
          local lang = ft_to_parser[ft] or ft
          if not highlight_disabled[ft] then
            pcall(vim.treesitter.start, nil, lang)
          end
          if not indent_disabled[ft] then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  -- Ruby 向けの % キーでのブロック対応強化（do~end, if~end 等）
  { "vim-scripts/ruby-matchit" },

  -- Neovim の LSP（Language Server Protocol）設定
  { "neovim/nvim-lspconfig" },

  -- ファイルやディレクトリにアイコンを表示する（nvim-tree や lualine で使用）
  {
    "nvim-tree/nvim-web-devicons",
    lazy = false,
    priority = 1000,
  },

  -- Git 操作を Neovim 上で行える（:Git, :Gdiff など）
  { "tpope/vim-fugitive" },

  -- 行末の空白を可視化
  { "bronson/vim-trailing-whitespace" },

  -- Git の変更行をサイン表示（+/-）したり、ステージ操作などが可能
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("gitsigns").setup({
        -- 大きなファイルで無効化（1000行以上）
        max_file_length = 1000,
      })
    end
  },

  -- 補完エンジン本体（LSP, buffer, path 等と組み合わせる）
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      -- LSP の補完ソース
      "hrsh7th/cmp-nvim-lsp",
      -- バッファ内の単語を補完ソースにする
      "hrsh7th/cmp-buffer",
      -- ファイルパス補完
      "hrsh7th/cmp-path",
      -- コマンドライン補完（: コマンドなど）
      "hrsh7th/cmp-cmdline",
      -- スニペットエンジン
      "L3MON4D3/LuaSnip",
      -- LuaSnip と連携する cmp プラグイン
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      require("config.cmp") -- cmp の設定は別ファイルに分けて管理
    end
  },

  -- ripgrep を使った高速な全文検索（quickfix リストに表示）
  { "jremmen/vim-ripgrep" },

  -- LSP の補完用（`cmp-nvim-lsp` 単体で指定しておくと明示的で安全）
  { "hrsh7th/cmp-nvim-lsp" },

  -- Telescope 本体（ファジーファイル検索、live_grep など多用途）
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim" }, -- Telescope の必須依存ライブラリ
  },

  -- Telescope をネイティブな fzf で高速化するプラグイン（ビルド必要）
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    build = "make"
  },

  -- ファイルツリー（ファイル管理 UI）
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<Leader>n", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      { "<Leader>j", "<cmd>NvimTreeFindFile<CR>", desc = "Find file in tree" },
    },
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        renderer = {
          symlink_destination = false,
        },
        view = {
          adaptive_size = true,
          side = "left"
        },
        actions = {
          open_file = {
            window_picker = {
              enable = false,  -- ウィンドウ選択を無効化
            },
          },
        },
        git = {
          enable = true,
          ignore = false,  -- gitignoreされているファイルも表示
          show_on_dirs = true,
          show_on_open_dirs = true,
        },
        filters = {
          dotfiles = false,  -- ドットファイルを表示
          git_ignored = false,  -- gitignoreされているファイルを表示
        }
      })
    end
  },

  -- 仮想的なターミナル上のバッファ位置を調整（ウィンドウリサイズツール）
  { "simeji/winresizer" },

  -- タブ・バッファをリッチに表示するライン（上部バー）
  { "akinsho/bufferline.nvim" },

  -- ステータスライン表示用（モード、ファイル名、Git 状態など）
  {
    "nvim-lualine/lualine.nvim",
    event = { "BufReadPre", "BufNewFile" }
  },

  -- Catppuccin カラースキーム（やさしいパステルカラー）
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "frappe",
        transparent_background = true,
      })
      vim.cmd.colorscheme("catppuccin")
    end
  },

  -- Solarized8 カラースキーム（落ち着いた配色）
  { "lifepillar/vim-solarized8" },

  -- Tokyonight カラースキーム
  { "folke/tokyonight.nvim", lazy = false, priority = 1000 },


  -- Markdown のライブプレビュー（ブラウザで表示）
  { "iamcco/markdown-preview.nvim", build = "cd app && yarn install" },

  -- tagジャンプ
  {
    'stevearc/aerial.nvim',
    opts = {
      backends = { "ctags" },
      ctags = {
        cmd = "/usr/local/bin/ctags",
        tags_file = "./.tags",
      },
      layout = {
        default_direction = "bottom" -- 水平方向なら "bottom"
      },
      close_automatic_events = { "switch_buffer" },
    },
    keys = {
      { "<leader>l", "<cmd>AerialToggle!<CR>", desc = "Toggle Aerial" },
    },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
  },
  {
    "hat0uma/csvview.nvim",
    ---@module "csvview"
    ---@type CsvView.Options
    opts = {
      parser = { comments = { "#", "//" } },
      keymaps = {
        -- Text objects for selecting fields
        textobject_field_inner = { "if", mode = { "o", "x" } },
        textobject_field_outer = { "af", mode = { "o", "x" } },
        -- Excel-like navigation:
        -- Use <Tab> and <S-Tab> to move horizontally between fields.
        -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
        -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
        jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
        jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
        jump_next_row = { "<Enter>", mode = { "n", "v" } },
        jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
      },
    },
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
  },
  -- Rust 開発環境
  {
    'mrcjkb/rustaceanvim',
    version = '^6',
    lazy = false,
    ft = { "rust" },
  },

  -- Cargo.toml の依存関係管理
  {
    'saecki/crates.nvim',
    event = { "BufRead Cargo.toml" },
    dependencies = { "nvim-cmp" },
    config = function()
      local crates = require('crates')
      crates.setup({
        completion = {
          cmp = { enabled = true },
        },
      })
    end,
  },

  -- conform.nvim - フォーマッター
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        svelte = { "prettier" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_fallback = true,
      },
    },
  },
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    -- config = true,
    -- keys = {
    --   { "<leader>a", nil, desc = "AI/Claude Code" },
    --   { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
    --   { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
    --   { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
    --   { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
    --   { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
    --   { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    --   { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
    --   {
    --     "<leader>as",
    --     "<cmd>ClaudeCodeTreeAdd<cr>",
    --     desc = "Add file",
    --     ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw" },
    --   },
    --   -- Diff management
    --   { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
    --   { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    -- },
    opts = {
      terminal = {
        provider = "none",
      }
    },
  }
}, {
  git = {
    url_format = "https://github.com/%s.git",
  },
})

-- カラースキーム設定
vim.cmd.colorscheme("catppuccin")

-- Treesitter 設定
--[[
require("nvim-treesitter.configs").setup {
  ensure_installed = { "lua", "typescript", "javascript", "svelte" },
  highlight = { enable = true },
}
]]

-- Telescope 設定
require("telescope").setup{
  defaults = {
    mappings = {
      i = {
        ["<C-u>"] = false
      },
    },
  },
  pickers = {
    oldfiles = {
      sort_lastused = true,
      sort_mru = true,
    },
  },
  extensions = {
    fzf = {},
  }
}
require("telescope").load_extension("fzf")

require("lualine").setup({
  options = {
    theme = "catppuccin",
    icons_enabled = true, -- アイコンを有効化
    component_separators = { left = '|', right = '|' },
    section_separators = { left = '', right = '' },
  },
  sections = {
    lualine_a = {'mode'},
    lualine_b = {},
    lualine_c = {
      {
        'filename',
        path = 1,
        shorting_target = 40, -- 長いパスを短縮（左側から）
        symbols = {
          modified = '[+]',      -- 編集済み
          readonly = '[-]',      -- 読み取り専用
          unnamed = '[No Name]'  -- 名前なしバッファ
        }
      }
    },
    lualine_x = {'encoding', 'fileformat', 'filetype'},
    lualine_y = {'progress'},
    lualine_z = {'location'}
  }
})

vim.opt.splitright = true

-- LSP 設定を読み込む
require("config.lsp")

vim.opt.shadafile = nil  -- ← これでデフォルトの `~/.local/share/nvim/shada/main.shada` を使用
vim.opt.shada = "!,'100" -- ← !:デフォルトレジスタ保存、':ファイル履歴（最大100）
vim.opt.sessionoptions = { "blank", "curdir" } -- バッファやウィンドウ状態を記録しない
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.yml.*",
  callback = function()
    vim.bo.filetype = "yaml"
  end,
})

-- chezmoi テンプレートファイル用 filetype 設定
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "dot_zshrc.tmpl", "dot_bashrc.tmpl" },
  callback = function()
    vim.bo.filetype = "zsh"
  end,
})
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "dot_gitconfig.tmpl",
  callback = function()
    vim.bo.filetype = "gitconfig"
  end,
})

-- 非アクティブウィンドウ/ペインの背景色を暗くする
-- Neovim 内の非アクティブウィンドウ用
-- vim.api.nvim_create_autocmd("ColorScheme", {
--   callback = function()
--     vim.cmd("highlight NormalNC guibg=#001a24")
--   end,
-- })
-- vim.cmd("highlight NormalNC guibg=#001a24")

-- tmux ペイン間移動用（透過時は無効）
-- vim.api.nvim_create_autocmd("FocusLost", {
--   callback = function()
--     vim.cmd("highlight Normal guibg=#292c3c") -- catppuccin frappe mantle (暗め)
--   end,
-- })
-- vim.api.nvim_create_autocmd("FocusGained", {
--   callback = function()
--     vim.cmd("highlight Normal guibg=#303446") -- catppuccin frappe base (通常背景)
--   end,
-- })
