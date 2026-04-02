#!/bin/zsh
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="屏幕常亮开关"
TARGET_NAME="ScreenAwakeToggle"
DIST_DIR="$PROJECT_ROOT/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"

# 优先使用完整 Xcode 工具链，避免某些机器只切到 Command Line Tools 时缺少 GUI 构建支持。
if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
fi

echo "==> 开始编译 SwiftUI app"
/usr/bin/swift build -c release --package-path "$PROJECT_ROOT"

BIN_DIR="$(/usr/bin/swift build -c release --package-path "$PROJECT_ROOT" --show-bin-path)"
EXECUTABLE_PATH="$BIN_DIR/$TARGET_NAME"

if [[ ! -f "$EXECUTABLE_PATH" ]]; then
    echo "未找到可执行文件：$EXECUTABLE_PATH" >&2
    exit 1
fi

echo "==> 打包 .app"
/bin/rm -rf "$APP_BUNDLE"
/bin/mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
/bin/cp "$PROJECT_ROOT/Support/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
/bin/cp "$EXECUTABLE_PATH" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
/bin/chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# 本机构建的 app 使用临时签名即可直接打开；失败也不阻塞本地运行。
/usr/bin/codesign --force --deep --sign - "$APP_BUNDLE" >/dev/null 2>&1 || true

echo "==> 创建桌面别名"
"$PROJECT_ROOT/scripts/create_desktop_alias.sh" "$APP_BUNDLE" "$APP_NAME" >/dev/null

echo
echo "构建完成"
echo "App 位置: $APP_BUNDLE"
echo "桌面别名: $HOME/Desktop/$APP_NAME"
