#!/bin/zsh
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "用法: $0 <app_bundle_path> [alias_name]" >&2
    exit 1
fi

APP_PATH="$1"
ALIAS_NAME="${2:-屏幕常亮开关}"
DESKTOP_DIR="$HOME/Desktop"

if [[ ! -d "$APP_PATH" ]]; then
    echo "未找到 app：$APP_PATH" >&2
    exit 1
fi

/bin/rm -rf "$DESKTOP_DIR/$ALIAS_NAME" "$DESKTOP_DIR/$ALIAS_NAME.alias" "$DESKTOP_DIR/$ALIAS_NAME.app"

APP_PATH_ESCAPED="${APP_PATH//\"/\\\"}"
ALIAS_NAME_ESCAPED="${ALIAS_NAME//\"/\\\"}"

/usr/bin/osascript <<APPLE
set appTarget to POSIX file "$APP_PATH_ESCAPED" as alias
tell application "Finder"
    set createdAlias to make new alias file to appTarget at (path to desktop folder)
    set name of createdAlias to "$ALIAS_NAME_ESCAPED"
end tell
APPLE

echo "$DESKTOP_DIR/$ALIAS_NAME"
