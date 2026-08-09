local wezterm = require 'wezterm'

return {
	-- Layout
	{
		brief = "Layout: Dev",
		doc = "開発用のレイアウト (nvim / 開発サーバー / Claude Code)",
		action = wezterm.action.SendString("vde-layout dev\n"),
	},

	-- Util
	{
		brief = "Copy CWD to Clipboard",
		doc = "実行ディレクトリの絶対パスをクリップボードに書き込む",
		action = wezterm.action.SendString("pwd | pbcopy\n"),
	},
	{
		brief = "Copy nvim File Path",
		doc = "nvim で開いているファイルの絶対パスをクリップボードに書き込む",
		action = wezterm.action.SendString(":let @+ = expand('%:p')\n"),
	},

	-- SF コマンド
	{
		brief = "SF: Login to Org (Web)",
		doc = "ブラウザを開いて Salesforce Org にログインする",
		action = wezterm.action.SendString("sf org login web\n"),
	},
	{
		brief = "SF: List Orgs",
		doc = "認証済みの Org 一覧を表示する",
		action = wezterm.action.SendString("sf org list\n"),
	},
	{
		brief = "SF: Display Org Info",
		doc = "デフォルト Org の詳細情報を表示する",
		action = wezterm.action.SendString("sf org display\n"),
	},
	{
		brief = "SF: Create Project",
		doc = "新しい Salesforce プロジェクトを作成する (名前は自分で入力)",
		action = wezterm.action.SendString("sf project generate --name "),
	},
	{
		brief = "SF: Deploy Metadata",
		doc = "ローカルのメタデータをデフォルト Org にデプロイする",
		action = wezterm.action.SendString("sf project deploy start\n"),
	},
	{
		brief = "SF: Retrieve Metadata",
		doc = "デフォルト Org からメタデータをローカルに取得する",
		action = wezterm.action.SendString("sf project retrieve start\n"),
	},
	{
		brief = "SF: Run Apex (Anonymous)",
		doc = "Apex コードを匿名で実行する (ファイルは自分で指定)",
		action = wezterm.action.SendString("sf apex run --file "),
	},
	{
		brief = "SF: Run Apex Tests",
		doc = "Apex テストをすべて実行する",
		action = wezterm.action.SendString("sf apex run test --test-level RunLocalTests --result-format human\n"),
	},
	{
		brief = "SF: Open Org in Browser",
		doc = "デフォルト Org をブラウザで開く",
		action = wezterm.action.SendString("sf org open\n"),
	},
	{
		brief = "SF: Logout from Org",
		doc = "デフォルト Org からログアウトする",
		action = wezterm.action.SendString("sf org logout --no-prompt\n"),
	},}
