vim.g.mapleader = " "

----------------------------------------------------
-- lazy.nvim のブートストラップ
----------------------------------------------------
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

require("lazy").setup({

  ----------------------------------------------------
  -- UI: 通知・メッセージ [folke/noice.nvim]
  -- コマンドラインやLSPメッセージをリッチなUIで表示する
  ----------------------------------------------------
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
    config = function()
      require("noice").setup({
        lsp = {
          override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
          },
        },
        presets = {
          bottom_search = true,
          command_palette = true,
          long_message_to_split = true,
        },
      })
    end,
  },

  ----------------------------------------------------
  -- UI: ファイルエクスプローラー [stevearc/oil.nvim]
  -- バッファとしてディレクトリを開いて操作できる
  -- <Leader>ee / - で開く
  ----------------------------------------------------
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        columns = { "icon" },
        view_options = { show_hidden = true },
      })
      vim.keymap.set("n", "<Leader>ee", "<cmd>Oil<cr>",  { desc = "Open file explorer" })
      vim.keymap.set("n", "-",          "<cmd>Oil<cr>",  { desc = "Open parent directory" })
    end,
  },

  ----------------------------------------------------
  -- UI: 補完 [saghen/blink.cmp]
  -- LSP / パス / スニペット / バッファから補完候補を表示する
  ----------------------------------------------------
  {
    "saghen/blink.cmp",
    version = "*",
    opts = {
      keymap = { preset = "default" },
      appearance = { nerd_font_variant = "mono" },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      cmdline = {
        sources = function()
          local type = vim.fn.getcmdtype()
          if type == ":" then return { "cmdline" } end
          if type == "/" or type == "?" then return { "buffer" } end
          return {}
        end,
      },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
      },
    },
  },

  ----------------------------------------------------
  -- UI: カラースキーム [rebelot/kanagawa.nvim]
  -- Kanagawa Dragon テーマ（透過あり）
  ----------------------------------------------------
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    config = function()
      require("kanagawa").setup({ theme = "dragon", transparent = true })
      vim.cmd("colorscheme kanagawa-dragon")
    end,
  },

  ----------------------------------------------------
  -- UI/エディタ: 統合ユーティリティ [folke/snacks.nvim]
  -- picker: ファイル検索・grep・バッファ切り替え
  -- dashboard: 起動画面 / lazygit: Git TUI / scroll: スムーズスクロール
  -- picker: <leader>ff / <leader>fg / <leader>fb
  -- lazygit: <leader>gg
  ----------------------------------------------------
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      -- ファイル検索・grep・バッファ切り替えUI
      picker = { enabled = true },
      -- 起動画面
      dashboard = {
        enabled = true,
        preset = {
          header = table.concat({
            "",
            " ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
            " ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
            " ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
            " ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
            " ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
            " ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
            "",
          }, "\n"),
          keys = {
            { icon = " ", key = "n", desc = "New File",    action = ":enew" },
            { icon = " ", key = "c", desc = "Open Config", action = ":edit ~/.config/nvim/init.lua" },
            { icon = " ", key = "q", desc = "Quit",        action = ":qa" },
          },
        },
      },
      -- lazygit 統合
      lazygit = { enabled = true },
      -- スムーズスクロール
      scroll = { enabled = true },
    },
    keys = {
      { "<leader>ff", function() Snacks.picker.files() end,   desc = "Find files" },
      { "<leader>fg", function() Snacks.picker.grep() end,    desc = "Grep" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>gg", function() Snacks.lazygit() end,        desc = "Git: lazygit" },
    },
  },

  ----------------------------------------------------
  -- エディタ: シンタックスハイライト [nvim-treesitter/nvim-treesitter]
  -- パーサーベースの高精度ハイライト
  ----------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function(_, opts)
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if not ok then return end
      configs.setup(opts)
    end,
    opts = {
      ensure_installed = { "lua", "vim", "vimdoc", "javascript", "typescript", "python", "markdown", "markdown_inline", "apex", "soql", "sosl", "sflog" },
      highlight = { enable = true },
    },
  },

  ----------------------------------------------------
  -- エディタ: コンテキスト表示 [nvim-treesitter/nvim-treesitter-context]
  -- 画面上部に現在いる関数/クラス名をスティッキー表示する
  ----------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter-context",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("treesitter-context").setup()
    end,
  },

  ----------------------------------------------------
  -- エディタ: パンくずリスト（winbar）[Bekaboo/dropbar.nvim]
  -- ファイル内の現在位置をウィンドウ上部に表示する
  -- <leader>; でピック / [; ]; でコンテキスト移動
  ----------------------------------------------------
  {
    "Bekaboo/dropbar.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    config = function()
      local dropbar_api = require("dropbar.api")
      vim.keymap.set("n", "<leader>;", dropbar_api.pick, { desc = "Dropbar pick" })
      vim.keymap.set("n", "[;", dropbar_api.goto_context_start, { desc = "Dropbar prev context" })
      vim.keymap.set("n", "];", dropbar_api.select_next_context, { desc = "Dropbar next context" })
    end,
  },

  ----------------------------------------------------
  -- UI: ステータスライン [nvim-lualine/lualine.nvim]
  -- 下部バーにファイル名・SF ターゲット org などを表示する
  ----------------------------------------------------
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = { theme = "kanagawa" },
        sections = {
          lualine_c = {
            "filename",
            { function()
                local ok, sf = pcall(require, "sf")
                if not ok then return "" end
                return sf.get_target_org()
              end, icon = "" },
          },
        },
      })
    end,
  },

  ----------------------------------------------------
  -- ファジーファインダー [ibhagwan/fzf-lua]
  -- fzf ベースのファイル/コマンド検索UI（sf.nvim でも使用）
  ----------------------------------------------------
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
  },

  ----------------------------------------------------
  -- Salesforce 開発 [xixiaofinland/sf.nvim]
  -- Apex/LWC のプッシュ・取得・テスト・カバレッジ操作
  ----------------------------------------------------
  {
    "xixiaofinland/sf.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "ibhagwan/fzf-lua",
    },
    config = function()
      require("sf").setup({
        enable_hotkeys = false,
        fetch_org_list_at_nvim_start = true,
        types_to_retrieve = {
          "ApexClass",
          "ApexTrigger",
          "StaticResource",
          "LightningComponentBundle",
          "AuraDefinitionBundle",
        },
      })

      local sf = require("sf")
      -- Org
      vim.keymap.set("n", "<leader>ss", sf.set_target_org,         { desc = "SF: set target org" })
      vim.keymap.set("n", "<leader>sf", sf.fetch_org_list,         { desc = "SF: fetch org list" })
      -- Push / Retrieve
      vim.keymap.set("n", "<leader>sp", sf.save_and_push,          { desc = "SF: push file" })
      vim.keymap.set("n", "<leader>sr", sf.retrieve,               { desc = "SF: retrieve file" })
      vim.keymap.set("n", "<leader>sd", sf.diff_in_target_org,     { desc = "SF: diff with org" })
      -- Metadata
      vim.keymap.set("n", "<leader>ml", sf.list_md_to_retrieve,    { desc = "SF: list metadata" })
      vim.keymap.set("n", "<leader>mt", sf.list_md_type_to_retrieve, { desc = "SF: list metadata types" })
      -- Terminal
      vim.keymap.set("n", "<leader><leader>", sf.toggle_term,      { desc = "SF: toggle terminal" })
      -- Test（カバレッジなし）
      vim.keymap.set("n", "<leader>ta", sf.run_all_tests_in_this_file, { desc = "SF: run all tests" })
      vim.keymap.set("n", "<leader>tt", sf.run_current_test,       { desc = "SF: run test under cursor" })
      vim.keymap.set("n", "<leader>to", sf.open_test_select,       { desc = "SF: select & run test" })
      -- Test（カバレッジあり）
      vim.keymap.set("n", "<leader>tA", sf.run_all_tests_in_this_file_with_coverage, { desc = "SF: run all tests + coverage" })
      vim.keymap.set("n", "<leader>tT", sf.run_current_test_with_coverage, { desc = "SF: run test + coverage" })
      -- Coverage 表示
      vim.keymap.set("n", "\\s", sf.toggle_sign,                   { desc = "SF: toggle coverage sign" })
      vim.keymap.set("n", "]v", sf.uncovered_jump_forward,         { desc = "SF: next uncovered" })
      vim.keymap.set("n", "[v", sf.uncovered_jump_backward,        { desc = "SF: prev uncovered" })
      -- sObject / ctags
      vim.keymap.set("n", "<leader>sb", "<cmd>SF sobject refresh ALL<cr>", { desc = "SF: refresh sObjects" })
      vim.keymap.set("n", "<leader>ct", sf.create_ctags,           { desc = "SF: create ctags" })
    end,
  },

  ----------------------------------------------------
  -- エディタ: Markdown レンダリング [MeanderingProgrammer/render-markdown.nvim]
  -- バッファ内で Markdown をリッチ表示する
  ----------------------------------------------------
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {},
  },

  ----------------------------------------------------
  -- エディタ: インデント・チャンク可視化 [shellRaining/hlchunk.nvim]
  -- インデントレベルと現在のコードブロックを強調表示する
  ----------------------------------------------------
  {
    "shellRaining/hlchunk.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("hlchunk").setup({
        chunk = { enable = true },
        indent = { enable = true },
        line_num = { enable = true },
        blank = { enable = false },
      })
    end,
  },

  ----------------------------------------------------
  -- Git: 差分表示（行単位）[lewis6991/gitsigns.nvim]
  -- ガター表示・ハンク操作・blame
  -- ]c [c でハンク移動 / <leader>h* で操作
  ----------------------------------------------------
  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    config = function()
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local function map(mode, l, r, desc)
            vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
          end
          map("n", "]c", gs.next_hunk,    "Git: next hunk")
          map("n", "[c", gs.prev_hunk,    "Git: prev hunk")
          map("n", "<leader>hs", gs.stage_hunk,   "Git: stage hunk")
          map("n", "<leader>hr", gs.reset_hunk,   "Git: reset hunk")
          map("n", "<leader>hp", gs.preview_hunk, "Git: preview hunk")
          map("n", "<leader>hb", gs.blame_line,   "Git: blame line")
          map("n", "<leader>hd", gs.diffthis,     "Git: diff this")
        end,
      })
    end,
  },

  ----------------------------------------------------
  -- Git: diff ビューア [sindrets/diffview.nvim]
  -- <leader>dv で差分表示 / <leader>dh でファイル履歴
  ----------------------------------------------------
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>dv", "<cmd>DiffviewOpen<cr>",           desc = "Git: diff view" },
      { "<leader>dh", "<cmd>DiffviewFileHistory %<cr>",  desc = "Git: file history" },
    },
  },

  ----------------------------------------------------
  -- エディタ: 自動保存 [okuuva/auto-save.nvim]
  -- InsertLeave 時に自動でファイルを保存する
  -- 通常バッファのみ対象（読み取り専用・編集不可は除外）
  ----------------------------------------------------
  {
    "okuuva/auto-save.nvim",
    event = { "InsertLeave" },
    opts = {
      trigger_events = {
        immediate_save = { "InsertLeave" },
        defer_save     = {},
      },
      condition = function(buf)
        if vim.fn.getbufvar(buf, "&buftype") ~= "" then return false end
        if vim.fn.getbufvar(buf, "&readonly") == 1 then return false end
        if vim.fn.getbufvar(buf, "&modifiable") == 0 then return false end
        return true
      end,
      write_all_buffers = false,
      noautocmd = false,
    },
  },
})

----------------------------------------------------
-- 基本オプション
----------------------------------------------------
vim.opt.number = true
vim.opt.relativenumber = true

-- ヤンク/削除/貼り付けをOSのクリップボードと自動同期する
vim.opt.clipboard = "unnamedplus"

-- 外部での変更を自動で再読み込み
vim.opt.autoread = true
vim.opt.updatetime = 1000
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "checktime",
})

-- Markdown はソフトラップを有効にする
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

----------------------------------------------------
-- カスタムコマンド
----------------------------------------------------
require("commands")
