# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a Neovim configuration repository containing both legacy Vim configuration (_init.vim) and modern Lua-based configuration (init.lua). The repository supports multiple programming languages with extensive plugin management through vim-plug and lazy.nvim.

## Key Configuration Files

- `init.lua` - Main Neovim configuration using lazy.nvim plugin manager
- `_init.vim` - Legacy Vim configuration using vim-plug
- `lua/config/cmp.lua` - nvim-cmp completion configuration
- `lua/config/lsp.lua` - LSP (Language Server Protocol) configuration
- `lua/remap.lua` - Key mappings
- `lua/base.lua` - Basic Vim options and settings
- `ftplugin/ruby.vim` - Ruby-specific settings

## Plugin Management

Two plugin managers are used:
- **lazy.nvim** - Modern Lua-based plugin manager (primary)
- **vim-plug** - Legacy Vim plugin manager

## Language Support

### Ruby
- Ruby LSP via ruby-lsp and solargraph
- RuboCop integration for linting and formatting
- Docker-based RuboCop execution with path mapping
- Ruby-specific settings in ftplugin/ruby.vim

### JavaScript/TypeScript
- Flow and TypeScript LSP support
- ESLint and Prettier integration
- React/JSX support with vim-jsx-pretty
- Svelte support

### Other Languages
- Go (vim-go)
- Elm (elm.vim)
- Vue (vim-vue)
- Markdown with preview
- Coffee Script
- Slim templates

## Key Features

### Code Completion
- nvim-cmp with multiple sources (LSP, buffer, path, snippets)
- LuaSnip for snippets
- Custom key mappings (C-n/C-p for navigation, C-y for confirmation)

### File Management
- nvim-tree for file exploration
- Telescope for fuzzy finding and live grep
- CtrlP for legacy file navigation

### Linting & Formatting
- ALE (Asynchronous Lint Engine) for real-time linting
- Custom format and reload function
- Language-specific fixers (prettier, rubocop)

### Git Integration
- vim-fugitive for Git operations
- Gitsigns for Git status indicators

## Key Mappings

Leader key: `<Space>`

### General
- `<Leader>w` - Save file
- `<Leader><Space>` - Clear search highlighting
- `<Leader>n` - Toggle file tree
- `<Leader>f` - Telescope find files
- `<Leader>g` - Telescope live grep
- `<Leader>m` - Recent files
- `<Leader>s` - Format and reload
- `<Leader>l` - Toggle tags/outline

### Linting
- `<C-j>` - Next lint error
- `<C-k>` - Previous lint error

## Docker Integration

The configuration includes Docker-specific settings for RuboCop:
- RuboCop executable path: `/Users/yamamoto/projects/myproject/bin/rubocop`
- Path mapping for Docker containers: `/Users/yamamoto/projects/myproject/volumes/app` → `/app`

## Color Schemes

Multiple color schemes available:
- solarized8_dark_high (default)
- catppuccin
- Various Tomorrow themes
- Hybrid themes

## 設定ルール

- 新しい言語設定を追加する際、LSP などで代替できる場合は treesitter の parser を入れない
  - 例: Rust は rustaceanvim（rust-analyzer）がセマンティックハイライトとインデントを提供するため、treesitter は不要

## Architecture Notes

The configuration uses a hybrid approach:
1. Legacy _init.vim for compatibility and established workflows
2. Modern init.lua leveraging Neovim's Lua capabilities
3. Modular Lua configuration in the lua/ directory
4. Language-specific settings in ftplugin/

The lazy.nvim setup is well-organized with plugin-specific configurations and lazy loading for performance.