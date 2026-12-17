#!/usr/bin/env bash
# ESP32 全流程开发环境一键安装（幂等，可重复运行）
# 用法: bash setup.sh
# 产物（均不入 git）:
#   v5.5.6/esp-idf/          IDF 源码+子模块+全部工具链+Python venv（EIM 布局）
#   tools/downloads/eim*.exe EIM 安装器本体
#   bin/activate.ps1         EIM 生成的激活脚本（权威环境源）
#   bin/idf-cmd.bat          由 activate.ps1 生成的 cmd 激活包装（规避 MSYS 限制）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
IDF_VERSION="v5.5.6"
TARGETS="${IDF_TARGETS:-esp32s3}"
EIM_EXE="$ROOT/tools/downloads/eim-cli-windows-x64.exe"
# 关键经验（本机实测）:
#  1. 本机系统代理 127.0.0.1:7897 会劫持 EIM 的下载 → 必须 NO_PROXY=*
#  2. IDF 源码走官方中国镜像 git.espressif.com.cn（gh-proxy 克隆大仓会卡死）
#  3. 工具链走 dl.espressif.cn/github_assets；pip 走阿里云
#  4. -i 必须带 v 前缀；工具目录相对 --path(IDF 目录) 解析
#  5. git-bash 的 MSYSTEM 会让 idf.py 直接退出 → 一律经 bin/idf-cmd.bat 执行
#  6. 激活 profile 必须用 --activation-script-path-override 指到 $ROOT/bin，否则 EIM 写到
#     默认的 C:\Espressif\tools（本机曾因此靠残留文件才收割成功——新机器会直接失败）
export NO_PROXY='*' no_proxy='*'

log() { echo "[esp_ide setup] $*"; }

# ---------- 1. EIM 安装器 ----------
if [ ! -s "$EIM_EXE" ]; then
    mkdir -p "$(dirname "$EIM_EXE")"
    EIM_URL="https://gh-proxy.com/https://github.com/espressif/idf-im-ui/releases/download/v0.23.4/eim-cli-windows-x64.exe"
    # 首选本工作空间的分段下载器（12 段并行+断点续传）；单独克隆本仓库到其它 PC 时没有它，
    # 退回 curl（EIM 本体约 20MB，一般网络可直下）
    if [ -x /d/ELE/tools/stm32_ide/bin/pfetch.sh ]; then
        log "下载 EIM CLI（pfetch 并行）..."
        bash /d/ELE/tools/stm32_ide/bin/pfetch.sh "$EIM_URL" "$EIM_EXE"
    else
        log "下载 EIM CLI（curl）..."
        curl -fL --retry 3 --connect-timeout 30 -o "$EIM_EXE" "$EIM_URL"
    fi
fi

# ---------- 2. 安装 IDF + 工具链 ----------
IDF_DIR=$(ls -d "$ROOT"/v*/esp-idf 2>/dev/null | sort -V | tail -1 || true)
if [ -n "$IDF_DIR" ] && [ -f "$ROOT/bin/activate.ps1" ] && [ "${1:-}" != "--force" ]; then
    log "已安装于 $IDF_DIR，跳过（强制重装请加 --force）"
else
    log "EIM 安装 IDF $IDF_VERSION（目标 $TARGETS）..."
    # install 若因工具阶段失败（目录非空等），用 fix 续装
    "$EIM_EXE" install -p "$ROOT" -i "$IDF_VERSION" -t "$TARGETS" -n true \
        --esp-idf-json-path "$(cygpath -w "$ROOT/tools")" \
        --activation-script-path-override "$(cygpath -w "$ROOT/bin")" \
        --idf-mirror "https://git.espressif.com.cn" \
        -m "https://dl.espressif.cn/github_assets" \
        --pypi-mirror "https://mirrors.aliyun.com/pypi/simple" \
        --tool-install-folder-name tools --tool-download-folder-name downloads \
        --do-not-track true -v | tee "$ROOT/temp/eim-install.log" | grep -viE "^\s*$" | tail -5 \
        || true
    IDF_DIR=$(ls -d "$ROOT"/v*/esp-idf 2>/dev/null | sort -V | tail -1 || true)
    if [ -z "$IDF_DIR" ]; then
        log "install 未完成（详见 temp/eim-install.log）"; exit 1
    fi
    "$EIM_EXE" fix --path "$(cygpath -w "$IDF_DIR")" \
        --tool-install-folder-name tools --tool-download-folder-name downloads \
        --activation-script-path-override "$(cygpath -w "$ROOT/bin")" \
        -m "https://dl.espressif.cn/github_assets" \
        --pypi-mirror "https://mirrors.aliyun.com/pypi/simple" \
        -n true --do-not-track true -v | tee "$ROOT/temp/eim-fix.log" | tail -3
fi

# ---------- 3. 激活脚本就位 + 生成 idf-cmd.bat ----------
# EIM 已由 --activation-script-path-override 把 profile 写进 bin/（Microsoft.*.PowerShell_profile.ps1）。
# 归一化成 bin/activate.ps1（幂等）；找不到时再兜底扫一次默认目录（供旧布局机器使用）
log "生成 bin/activate.ps1 与 bin/idf-cmd.bat ..."
python -I - "$ROOT" <<'EOF'
import subprocess, sys, os, glob, io
root = sys.argv[1]
act = os.path.join(root, 'bin', 'activate.ps1')
if not os.path.isfile(act):
    cands = glob.glob(os.path.join(root, 'bin', 'Microsoft.*.PowerShell_profile.ps1')) + \
            glob.glob(os.path.join(root, 'v*', 'esp-idf', 'Microsoft.*.PowerShell_profile.ps1')) + \
            glob.glob(r'C:\Espressif\tools\Microsoft.*.PowerShell_profile.ps1')
    if not cands:
        sys.exit('EIM 未生成激活 profile（bin/ 与 C:\Espressif\tools 均无）——请查看 temp/eim-install.log')
    import shutil; shutil.copy(cands[0], act)
out = subprocess.run(['powershell','-NoProfile','-ExecutionPolicy','Bypass','-File',
    act, '-e'], capture_output=True, text=True).stdout
pairs, path_val = [], None
for line in out.splitlines():
    if '=' not in line: continue
    k, v = line.split('=', 1)
    if k == 'PATH': path_val = v
    elif k != 'SYSTEM_PATH': pairs.append((k, v))
if not path_val or not pairs:
    sys.exit('activate.ps1 -e 输出异常')
with io.open(os.path.join(root, 'bin', 'idf-cmd.bat'), 'w', newline='\r\n') as f:
    f.write('@echo off\r\nrem generated from activate.ps1, do not edit\r\n')
    f.write('set "MSYSTEM="\r\n')
    for k, v in pairs:
        f.write(f'set "{k}={v}"\r\n')
    f.write(f'set "PATH={path_val};%PATH%"\r\n')
    f.write('"%IDF_PYTHON_ENV_PATH%\\Scripts\\python.exe" "%IDF_PATH%\\tools\\idf.py" %*\r\n')
print('idf-cmd.bat generated, vars:', len(pairs))
EOF

# ---------- 4. 验证 ----------
log "运行冒烟验证..."
bash "$ROOT/verify/smoke.sh"
log "完成。编译等命令: bash $ROOT/bin/idf.sh build；交互激活: source $ROOT/bin/env.sh"
