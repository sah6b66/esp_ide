# ESP-IDF 环境激活（git-bash）
# 用法: source /d/ELE/tools/esp_ide/bin/env.sh
# 原理: 经 cmd 执行 export.bat，把激活后的环境变量收割回 bash
_ESP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export IDF_TOOLS_PATH="$(cygpath -w "$_ESP_ROOT/tools")"

# 幂等：已激活则跳过
if [ -n "${ESP_IDF_ENV_ACTIVE:-}" ]; then
    return 0 2>/dev/null || true
fi

if [ ! -f "$_ESP_ROOT/esp-idf/export.bat" ]; then
    echo "错误: 未找到 $_ESP_ROOT/esp-idf/export.bat，请先运行 bash $_ESP_ROOT/setup.sh" >&2
    return 1
fi

# 收割 export.bat 输出的环境变量
_env_dump=$(cd "$_ESP_ROOT/esp-idf" && cmd //c "set IDF_TOOLS_PATH=$(cygpath -w "$_ESP_ROOT/tools")&& call export.bat >nul 2>&1 && set" 2>/dev/null)
if [ -z "$_env_dump" ]; then
    echo "错误: export.bat 执行失败，请先运行 bash $_ESP_ROOT/setup.sh" >&2
    return 1
fi

# IDF 相关变量直接取值
_idf_vars=(IDF_PATH IDF_PYTHON_ENV_PATH IDF_TOOLS_PATH IDF_CCACHE_ENABLE)
for _k in "${_idf_vars[@]}"; do
    _v=$(echo "$_env_dump" | sed -n "s/^$_k=//p" | head -1)
    [ -n "$_v" ] && export "$_k=$_v"
done

# PATH：取激活后的 PATH，逐段转成 posix 追加到当前 PATH 前
_win_path=$(echo "$_env_dump" | sed -n 's/^PATH=//p' | head -1)
if [ -n "$_win_path" ]; then
    _new_path=""
    IFS=';' read -ra _dirs <<< "$_win_path"
    for _d in "${_dirs[@]}"; do
        [ -n "$_d" ] && _new_path="$_new_path$(cygpath -u "$_d"):"
    done
    export PATH="$_new_path$PATH"
fi

export ESP_IDF_ENV_ACTIVE=1
echo "ESP-IDF 环境已激活: IDF_PATH=$IDF_PATH  idf.py=$(command -v idf.py || echo '?')"
unset _env_dump _win_path _new_path _dirs _d _k _v
