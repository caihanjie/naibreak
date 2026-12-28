#!/bin/bash
# 卸载 奶break：退出进程、移除 App 和登录自启动；保留图鉴、专注记录和设置。
set -euo pipefail
DEST="$HOME/Applications/NaiBreak.app"
LABEL="com.caihanjie.naibreak"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
EXE="$DEST/Contents/MacOS/NaiBreak"
UID_NUM=$(id -u)
"$EXE" --quit >/dev/null 2>&1 || true
launchctl bootout "gui/$UID_NUM/$LABEL" >/dev/null 2>&1 || true
pkill -f "$DEST/Contents/MacOS/NaiBreak" >/dev/null 2>&1 || true
rm -rf "$DEST" "$PLIST"
echo "已卸载 奶break。"
echo "图鉴、专注记录和设置保留在：$HOME/Library/Application Support/NaiBreak/"
