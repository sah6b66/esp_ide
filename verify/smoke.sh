#!/usr/bin/env bash
# ESP-IDF 环境冒烟验证：编译 hello_world（esp32s3 目标）并验证工具链完整性
set -euo pipefail
ESP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$ESP_ROOT/temp/smoke-$$"

# shellcheck disable=SC1091
source "$ESP_ROOT/bin/env.sh"

echo "== 1/4 工具链版本 =="
xtensa-esp-elf-gcc --version | head -1
ninja --version
python --version 2>/dev/null || python3 --version
echo "IDF_PATH=$IDF_PATH"
echo "IDF_PYTHON_ENV_PATH=$IDF_PYTHON_ENV_PATH"

echo "== 2/4 eim run / idf.py 可用性（经 cmd/bat，规避 MSYSTEM 限制）=="
ESP_IDF="$(cd "$ESP_ROOT/bin" && pwd)/idf.sh"
bash "$ESP_IDF" --version

echo "== 3/4 编译 hello_world (esp32s3) =="
rm -rf "$TMP"
mkdir -p "$TMP"
cp -r "$(cygpath -u "$IDF_PATH")/examples/get-started/hello_world/." "$TMP/"
cd "$TMP"
bash "$ESP_IDF" set-target esp32s3 >/dev/null 2>&1
bash "$ESP_IDF" build 2>&1 | tail -5

echo "== 4/4 产物检查 =="
ls -la build/hello_world.bin build/bootloader/bootloader.bin build/partition_table/partition-table.bin

rm -rf "$TMP"
echo "SMOKE PASS"
