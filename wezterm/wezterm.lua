local wezterm = require 'wezterm'

-- 設定ファイルがUNCパス経由(\\wsl.localhost\...)で読み込まれる場合、
-- 同一ディレクトリのモジュールが自動でrequireパスに追加されないため明示的に追加する
local config_dir = wezterm.config_file:match("(.*[/\\])")
if config_dir then
  package.path = config_dir .. "?.lua;" .. package.path
end

local config = wezterm.config_builder()

----------------------------------------------------
-- 基本設定
----------------------------------------------------
config.automatically_reload_config = true
config.font_size = 18.0
config.use_ime = true
config.enable_kitty_keyboard = false

-- 起動時にWSLを使用（ホームディレクトリで起動）
config.default_prog = { "wsl.exe", "--cd", "~" }

----------------------------------------------------
-- 外観・背景
----------------------------------------------------
config.color_scheme = 'Kanagawa (Gogh)'
config.window_background_opacity = 0.75
config.macos_window_background_blur = 20
config.window_background_gradient = {
  colors = { "#181616" },
}

-- タイトルバーを非表示にしてリサイズのみ有効
config.window_decorations = "RESIZE"
config.window_frame = {
  inactive_titlebar_bg = "none",
  active_titlebar_bg = "none",
}

----------------------------------------------------
-- タブバー
----------------------------------------------------
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = false
config.show_new_tab_button_in_tab_bar = false
config.colors = {
  tab_bar = {
    inactive_tab_edge = "none",
  },
}

----------------------------------------------------
-- パネル
----------------------------------------------------
-- 非アクティブパネルを暗くしてアクティブパネルを強調
config.inactive_pane_hsb = {
  saturation = 0.5,
  brightness = 0.6,
}

----------------------------------------------------
-- タブタイトルのカスタムフォーマット
----------------------------------------------------
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
  local background = "#282727"
  local foreground = "#a6a69c"
  local edge_background = "none"
  if tab.is_active then
    background = "#8ba4b0"
    foreground = "#181616"
  end
  local edge_foreground = background
  local title = "   " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "
  return {
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_LEFT_ARROW },
    { Background = { Color = background } },
    { Foreground = { Color = foreground } },
    { Text = title },
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_RIGHT_ARROW },
  }
end)

----------------------------------------------------
-- リーダーモード中の表示（右下にインジケーター）
----------------------------------------------------
wezterm.on("update-status", function(window, pane)
  if window:leader_is_active() then
    window:set_right_status(wezterm.format({
      { Background = { Color = "#e46876" } },
      { Foreground = { Color = "#181616" } },
      { Text = "  LEADER  " },
    }))
  else
    window:set_right_status("")
  end
end)

----------------------------------------------------
-- コマンドパレット拡張
----------------------------------------------------
wezterm.on("augment-command-palette", function(window, pane)
  return require("command_palette")
end)

----------------------------------------------------
-- キーバインド
----------------------------------------------------
config.disable_default_key_bindings = true
config.leader = { key = "q", mods = "CTRL", timeout_milliseconds = 2000 }
config.keys = require("keybinds").keys
config.key_tables = require("keybinds").key_tables

return config
