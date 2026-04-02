#!/bin/zsh
set -euo pipefail

ALIAS_NAME="${1:-屏幕常亮开关}"
DESKTOP_DIR="$HOME/Desktop"

/bin/rm -rf "$DESKTOP_DIR/$ALIAS_NAME" "$DESKTOP_DIR/$ALIAS_NAME.alias" "$DESKTOP_DIR/$ALIAS_NAME.app"

echo "已删除：$DESKTOP_DIR/$ALIAS_NAME"
