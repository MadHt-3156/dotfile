#!/bin/bash
set -e

DOTFILE="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$HOME/.config"
BIN="$HOME/.local/bin"

# --- OS判定 (WSLはLinuxとして扱いつつ区別できるようにしておく) ---
case "$(uname -s)" in
    Darwin)
        OS="macos"
        ;;
    Linux)
        if grep -qi microsoft /proc/version 2>/dev/null; then
            OS="wsl"
        else
            OS="linux"
        fi
        ;;
    *)
        OS="unknown"
        ;;
esac
echo "Detected OS: $OS"

link() {
    local src="$DOTFILE/$1"
    local dst="$CONFIG/$2"
    local parent
    parent="$(dirname "$dst")"

    mkdir -p "$parent"

    if [ -L "$dst" ]; then
        if [ "$(readlink "$dst")" = "$src" ]; then
            echo "Already linked: $dst"
        else
            rm "$dst"
            ln -s "$src" "$dst"
            echo "Relinked:  $dst → $src"
        fi
    elif [ -e "$dst" ]; then
        mv "$dst" "$dst.bak"
        echo "Backed up: $dst → $dst.bak"
        ln -s "$src" "$dst"
        echo "Linked:    $dst → $src"
    else
        ln -s "$src" "$dst"
        echo "Linked:    $dst → $src"
    fi
}

link_bin() {
    local src="$DOTFILE/bin/$1"
    local dst="$BIN/$1"

    mkdir -p "$BIN"
    chmod +x "$src"

    if [ -L "$dst" ]; then
        if [ "$(readlink "$dst")" = "$src" ]; then
            echo "Already linked: $dst"
        else
            rm "$dst"
            ln -s "$src" "$dst"
            echo "Relinked:  $dst → $src"
        fi
    elif [ -e "$dst" ]; then
        mv "$dst" "$dst.bak"
        echo "Backed up: $dst → $dst.bak"
        ln -s "$src" "$dst"
        echo "Linked:    $dst → $src"
    else
        ln -s "$src" "$dst"
        echo "Linked:    $dst → $src"
    fi
}

# --- Tools (全マシン共通) ---
link nvim         nvim
link wezterm      wezterm
link git          git
link starship.toml starship.toml

# --- GitHub CLI (hosts.yml は認証トークンを含むため除外) ---
link gh/config.yml gh/config.yml

# --- Claude (自動生成ファイルは除外) ---
link claude/settings.json claude/settings.json

# --- Scripts ---
link_bin vde-layout

# --- OSごとの追加設定 ---
# 例: macOS固有・WSL固有の設定はここに追加する
# (現時点ではマシン間の差分はなく、共通設定のみ)
case "$OS" in
    macos)
        :
        ;;
    wsl)
        :
        ;;
    linux)
        :
        ;;
esac

echo ""
echo "Setup complete on $OS."
