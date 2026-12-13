# ESP-IDF 环境激活（git-bash）
# 用法: source /d/ELE/tools/esp_ide/bin/env.sh
# 原理: 执行 EIM 生成的 bin/activate.ps1 -e（打印环境变量），收割回 bash
_ESP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 幂等：已激活则跳过
if [ -n "${ESP_IDF_ENV_ACTIVE:-}" ]; then
    return 0 2>/dev/null || true
fi

if [ ! -f "$_ESP_ROOT/bin/activate.ps1" ]; then
    echo "错误: 未找到 $_ESP_ROOT/bin/activate.ps1，请先运行 bash $_ESP_ROOT/setup.sh" >&2
    return 1
fi

_env_dump=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$_ESP_ROOT/bin/activate.ps1")" -e 2>/dev/null)
if [ -z "$_env_dump" ]; then
    echo "错误: activate.ps1 执行失败" >&2
    return 1
fi

# PATH 单独处理（分号分隔的 Windows 路径转 posix 后前置）
_win_path=$(echo "$_env_dump" | sed -n 's/^PATH=//p' | head -1)
if [ -n "$_win_path" ]; then
    _new_path=""
    IFS=';' read -ra _dirs <<< "$_win_path"
    for _d in "${_dirs[@]}"; do
        [ -n "$_d" ] && _new_path="$_new_path$(cygpath -u "$_d"):"
    done
    export PATH="$_new_path$PATH"
fi

# 其余 IDF_* / ESP_* 变量直接取值（跳过 SYSTEM_PATH）
_vars=$(echo "$_env_dump" | grep -E '^[A-Za-z_]+=' | grep -vE '^(PATH|SYSTEM_PATH)=')
while IFS='=' read -r _k _v; do
    [ -n "$_k" ] && [ -n "$_v" ] && export "$_k=$_v"
done <<< "$_vars"

# EIM 的 PATH 未含其自带 cmake（3.30.2），此处防御性补上，避免依赖系统 PATH
_idf_posix="$(cygpath -u "$IDF_PATH")"
for _cmbin in "$_idf_posix"/tools/cmake/*/cmake-*-windows-x86_64/bin; do
    [ -d "$_cmbin" ] && export PATH="$_cmbin:$PATH" && break
done

export ESP_IDF_ENV_ACTIVE=1
echo "ESP-IDF 已激活: IDF_PATH=$IDF_PATH"
echo "  idf.py: $(command -v idf.py || echo '(不在PATH,用 python \$IDF_PATH/tools/idf.py)')"
unset _env_dump _win_path _new_path _dirs _d _k _v _vars _idf_posix _cmbin
