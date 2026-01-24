-- Set Options

vim.o.tags = './.tags'
vim.o.number = true
vim.o.showmatch = true
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.smarttab = 2
vim.o.whichwrap = 'b,s,h,l,<,>,[,]'
vim.o.wildmenu = true
vim.o.showcmd = true
vim.o.smartcase = true
vim.o.ignorecase = true
vim.o.hlsearch = true
vim.o.autoindent = true
vim.o.hidden = true

-- ステータスライン設定
vim.o.statusline = '%F%m%r%h%w%=[%{&fileencoding}][%{&ff}][%c]'
vim.o.laststatus = 2

vim.o.noswapfile = true
vim.o.nobackup = true
vim.o.noundofile = true

vim.o.list = true
vim.o.clipboard = 'unnamed,unnamedplus'
-- vim.o.listchars = 'eol:¬,tab:▸\ ,trail:.'

vim.o.foldenable = true
vim.o.foldlevel = 1
vim.o.foldmethod = 'indent'
vim.o.foldnestmax = 4

vim.o.breakindent = true

vim.o.termguicolors = true
vim.o.backupcopy = 'yes'

vim.cmd('colorscheme solarized8_dark_high')
vim.cmd('syntax on')
vim.cmd('highlight LineNr ctermfg=darkyellow')
