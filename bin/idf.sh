#!/usr/bin/env bash
# 一次性执行 idf.py 命令（无需 source env.sh，代价是每次多 ~2s 激活开销）
# 用法: bash /d/ELE/tools/esp_ide/bin/idf.sh <idf.py 参数...>
# 例:   bash /d/ELE/tools/esp_ide/bin/idf.sh build
#       bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM5 flash monitor
set -euo pipefail
ESP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ -z "${ESP_IDF_ENV_ACTIVE:-}" ]; then
    # shellcheck disable=SC1091
    source "$ESP_ROOT/bin/env.sh"
fi
exec idf.py "$@"
