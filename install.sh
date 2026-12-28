#!/bin/bash
# 安装 奶break 到当前用户：~/Applications/NaiBreak.app + 登录自启动
set -euo pipefail
cd "$(dirname "$0")"
SRC="$PWD/dist/NaiBreak.app"
if [[ ! -d "$SRC" ]]; then
    echo "未找到 dist/NaiBreak.app，先构建…"
    ./build.sh
fi
DEST_DIR="$HOME/Applications"
DEST="$DEST_DIR/NaiBreak.app"
LABEL="com.caihanjie.naibreak"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
EXE="$DEST/Contents/MacOS/NaiBreak"
UID_NUM=$(id -u)

mkdir -p "$DEST_DIR" "$HOME/Library/LaunchAgents"
# 停掉旧实例
"$EXE" --quit >/dev/null 2>&1 || true
launchctl bootout "gui/$UID_NUM/$LABEL" >/dev/null 2>&1 || true
pkill -f "$DEST/Contents/MacOS/NaiBreak" >/dev/null 2>&1 || true

rm -rf "$DEST"
cp -R "$SRC" "$DEST"
xattr -dr com.apple.quarantine "$DEST" >/dev/null 2>&1 || true

cat > "$PLIST" <<PLIST_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$EXE</string>
        <string>--daemon</string>
    </array>
    <key>RunAtLoad</key><true/>
    <key>LimitLoadToSessionType</key><string>Aqua</string>
    <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST_EOF

launchctl bootstrap "gui/$UID_NUM" "$PLIST" >/dev/null 2>&1 || launchctl load -w "$PLIST" >/dev/null 2>&1 || true
# 等 launchd 把后台实例拉起来（最多 3 秒）
for _ in $(seq 1 30); do
    if "$EXE" --status >/dev/null 2>&1; then break; fi
    sleep 0.1
done
# 兜底：如果 launchd 没拉起来，直接后台启动一次
"$EXE" --status >/dev/null 2>&1 || "$EXE" --background >/dev/null 2>&1 || true
sleep 0.3
echo "已安装到：$DEST"
echo "登录自启动：$PLIST"
"$EXE" --status || true
