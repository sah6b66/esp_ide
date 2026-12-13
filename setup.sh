#!/usr/bin/env bash
# ESP32 全流程开发环境一键安装（幂等，可重复运行）
# 用法: bash setup.sh [--force]
# 产物: esp-idf/（框架源码）、tools/（工具链+Python venv，均不入 git）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
IDF_DIR="$ROOT/esp-idf"
IDF_VERSION="v5.5.6"
IDF_TARGETS="${IDF_TARGETS:-esp32s3}"          # 空格分隔；如 "esp32 esp32s3"
GH_PROXY="https://gh-proxy.com/https://github.com"
PIP_INDEX_URL="${PIP_INDEX_URL:-https://mirrors.aliyun.com/pypi/simple/}"

log() { echo "[esp_ide setup] $*"; }

# ---------- 1. ESP-IDF 源码 ----------
if [ -d "$IDF_DIR/.git" ] && [ "${1:-}" != "--force" ]; then
    log "esp-idf 已存在，跳过克隆（强制重装请加 --force）"
else
    log "克隆 ESP-IDF $IDF_VERSION（经 gh-proxy，含子模块，约 1GB，耐心等待）..."
    rm -rf "$IDF_DIR"
    git clone --depth 1 --branch "$IDF_VERSION" \
        --recurse-submodules --shallow-submodules --jobs 8 \
        -c url."https://gh-proxy.com/https://github.com/".insteadOf="https://github.com/" \
        "$GH_PROXY/espressif/esp-idf.git" "$IDF_DIR"
    # 把代理重写写进本仓库配置，后续 submodule update 也走代理
    git -C "$IDF_DIR" config url."https://gh-proxy.com/https://github.com/".insteadOf "https://github.com/"
fi

# ---------- 2. 安装工具链（xtensa-esp-elf / openocd / python venv 等） ----------
export IDF_TOOLS_PATH="$ROOT/tools"
export PIP_INDEX_URL
export IDF_PYTHON_CHECK_LIST_NO_CHECKS=1

if [ ! -d "$ROOT/tools" ] || [ ! -e "$ROOT/tools/.installed_$IDF_TARGETS" ]; then
    log "安装工具链（目标: $IDF_TARGETS，下载走 dl.espressif.com 直连）..."
    # install.bat 在 git-bash 下经 cmd 调用；目标列表转逗号分隔
    targets_csv=$(echo "$IDF_TARGETS" | tr ' ' ',')
    (cd "$IDF_DIR" && cmd //c "set IDF_TOOLS_PATH=$ROOT\\tools&& install.bat $targets_csv")
    mkdir -p "$ROOT/tools"
    touch "$ROOT/tools/.installed_$IDF_TARGETS"
else
    log "工具链已安装（tools/.installed_$IDF_TARGETS 存在），跳过"
fi

# ---------- 3. 验证 ----------
log "运行冒烟验证..."
bash "$ROOT/verify/smoke.sh"

log "完成。使用前先激活环境：source $ROOT/bin/env.sh"
