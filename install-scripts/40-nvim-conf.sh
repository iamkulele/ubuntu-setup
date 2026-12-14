#!/usr/bin/env bash
set -Eeuo pipefail

# macOS (Homebrew)
# brew install neovim git ripgrep fd
# Ubuntu / Debian
# sudo apt update && sudo apt install -y neovim git ripgrep fd-find build-essential

# 1. 备份旧配置（如果存在）并创建配置目录
[ -d ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak.$(date +%s)
mkdir -p ~/.config/nvim

# 2. 写入包含全部 6 个插件的完整 init.lua
cat << 'EOF' > ~/.config/nvim/init.lua
-- ==========================================
-- 1. 基础编辑器设置
-- ==========================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true             -- 显示行号
opt.relativenumber = true     -- 相对行号
opt.tabstop = 4               -- Tab 宽度
opt.shiftwidth = 4            -- 自动缩进宽度
opt.expandtab = true          -- Tab 转空格
opt.smartindent = true        -- 智能缩进
opt.termguicolors = true      -- 开启真彩色
opt.ignorecase = true         -- 搜索忽略大小写
opt.smartcase = true          -- 包含大写时区分大小写
opt.signcolumn = "yes"        -- 始终显示左侧符号列（防抖动）
opt.clipboard = "unnamedplus" -- 与系统剪贴板互通

-- ==========================================
-- 2. 自动安装并引导 lazy.nvim (插件管理)
-- ==========================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ==========================================
-- 3. 插件声明与核心配置
-- ==========================================
require("lazy").setup({
  -- [1] 模糊搜索: telescope.nvim
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "查找文件" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "全局搜索文本" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "切换缓冲区" },
    },
    config = function()
      require("telescope").setup({})
    end,
  },

  -- [2] 语法分析: nvim-treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "lua", "vim", "vimdoc", "python", "javascript", "typescript", "json", "bash", "markdown" },
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- [3] 自动补全: nvim-cmp
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp", -- LSP 补全源
      "hrsh7th/cmp-buffer",   -- 当前缓冲区词条补全
      "hrsh7th/cmp-path",     -- 文件路径补全
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }), -- 回车确认补全
          ["<Tab>"] = cmp.mapping.select_next_item(),       -- Tab 选择下一项
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),     -- Shift+Tab 上一项
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },

  -- [4] LSP 配置: nvim-lspconfig (搭配 mason 自动管理语言服务器)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      require("mason").setup()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      require("mason-lspconfig").setup({
        -- 默认自动安装的语言服务器，可按需增删
        ensure_installed = { "lua_ls", "pyright", "ts_ls" },
        handlers = {
          function(server_name)
            require("lspconfig")[server_name].setup({
              capabilities = capabilities,
            })
          end,
        },
      })

      -- LSP 常用快捷键（仅在附加到代码文件时生效）
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)      -- 跳转到定义
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)            -- 悬浮查看文档
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)  -- 变量重命名
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- 代码修复建议
        end,
      })
    end,
  },

  -- [5] 代码格式化: conform.nvim
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>f",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "格式化当前代码",
      },
    },
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          lua = { "stylua" },
          python = { "isort", "black" },
          javascript = { "prettier" },
          typescript = { "prettier" },
          json = { "prettier" },
        },
        -- 保存时自动格式化（若无外部格式化工具则回退使用 LSP 格式化）
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
      })
    end,
  },
})
EOF
