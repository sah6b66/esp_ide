#!/usr/bin/env bash
# 一次性执行 idf.py 命令（经 cmd + idf-cmd.bat，规避 git-bash 的 MSYSTEM 限制）
# 用法: bash /d/ELE/tools/esp_ide/bin/idf.sh <idf.py 参数...>
# 例:   bash /d/ELE/tools/esp_ide/bin/idf.sh build
#       bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM7 flash monitor
set -euo pipefail
ESP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BAT="$(cygpath -w "$ESP_ROOT/bin/idf-cmd.bat")"
if [ $# -eq 0 ]; then
    cmd //c "$BAT --help"
else
    cmd //c "$BAT $*"
fi
