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
-- 基础操作快捷键（保存 / 分屏 / 缓冲区 / 清除高亮）
-- ==========================================
local map = vim.keymap.set

-- 1. 快速保存与退出
map("n", "<leader>w", "<cmd>w<cr>", { desc = "快速保存文件" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "关闭当前窗口" })

-- 2. 分屏创建与窗口焦点切换（省去 Ctrl+w 前缀）
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "垂直分屏" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "水平分屏" })
map("n", "<C-h>", "<C-w>h", { desc = "切换到左侧窗口" })
map("n", "<C-j>", "<C-w>j", { desc = "切换到下方窗口" })
map("n", "<C-k>", "<C-w>k", { desc = "切换到上方窗口" })
map("n", "<C-l>", "<C-w>l", { desc = "切换到右侧窗口" })

-- 3. 缓冲区（Buffer）切换与关闭
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "上一个缓冲区" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "下一个缓冲区" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "关闭当前缓冲区" })

-- 4. 清除搜索高亮
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "清除搜索高亮" })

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
-- 3. 插件声明与核心配置（C/C++ + Go + Rust）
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

  -- [2] 语法分析: nvim-treesitter (C/C++、Go、Rust 及相关配置语言)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "lua", "vim", "vimdoc",
          "c", "cpp", "cmake",
          "go", "gomod", "gowork", "gosum",
          "rust", "toml",
        },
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
          -- ["<Tab>"] = cmp.mapping.select_next_item(),     -- Tab 选择下一项
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            else
              fallback()
            end
          end, { "i", "s" }),
          -- ["<S-Tab>"] = cmp.mapping.select_prev_item(),   -- Shift+Tab 上一项
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { "i", "s" }),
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

  -- [4] LSP 配置: nvim-lspconfig + mason (clangd / gopls / rust_analyzer)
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
        ensure_installed = { "clangd", "gopls", "rust_analyzer" },
        handlers = {
          function(server_name)
            require("lspconfig")[server_name].setup({
              capabilities = capabilities,
            })
          end,
        },
      })

      -- LSP 常用快捷键
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)        -- 跳转到定义
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)              -- 悬浮查看文档
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)    -- 变量重命名
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- 代码修复建议
        end,
      })
    end,
  },

  -- [5] 代码格式化: conform.nvim (clang_format / gofumpt / rustfmt)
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
          c = { "clang_format" },
          cpp = { "clang_format" },
          go = { "gofumpt" },
          rust = { "rustfmt" },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
      })
    end,
  },
  -- [6] 轻量文件管理: oil.nvim（像编辑文本一样管理目录与文件）
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" }, -- 可选图标，若终端无 Nerd Font 可去掉此行
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "打开当前所在目录" },
      { "<leader>e", "<cmd>Oil<cr>", desc = "打开目录视图" },
    },
    config = function()
      require("oil").setup({
        default_file_explorer = true, -- 接管默认目录浏览（如 nvim .）
        view_options = {
          show_hidden = true, -- 显示隐藏文件（如 .gitignore、.env）
        },
      })
    end,
  },
})
