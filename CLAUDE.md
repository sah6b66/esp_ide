# ESP32 开发环境（ESP-IDF v5.5.6 + EIM + xtensa-esp-elf）

本目录是 ESP32（重点 **ESP32-S3**）全流程软件开发工具链宿主，位于 `D:\ELE\tools\esp_ide`。
由乐鑫官方安装器 **EIM** 装成"版本自包含"布局：`v5.5.6/esp-idf/` 内含 IDF 源码、全部工具链
（xtensa-esp-elf 14.2 / cmake 3.30 / ninja / openocd / ccache）和独立 Python venv，整体可搬迁，不入 git。

## 新环境初始化（幂等）

```bash
bash setup.sh        # EIM 下载安装（官方中国镜像+NO_PROXY）→ 生成 idf-cmd.bat → 冒烟验证
```

## ⚠️ 三条铁律（本机实测）

1. **idf.py 必须经 `bin/idf.sh` 或 `bin/idf-cmd.bat` 执行**——git-bash 的 MSYS2 运行时会给子进程
   注入 `MSYSTEM=UCRT64`，idf.py 检测到即打警告退出（`env -u` 无效，注入发生在进程创建层）。
   bat 里 `set "MSYSTEM="` 清除后一切正常。
2. **凡走 EIM/pip/下载类工具，前置 `NO_PROXY='*'`**——本机系统代理 127.0.0.1:7897 会被这些
   工具读取并劫持请求（表现为 "error sending request"）。
3. **ESP32-S3 八线 PSRAM 启动即崩（死在 "Multicore app"）→ 先查 Flash 模式**：DIO+Octal 组合
   在部分板（早期 v0.2 硅，实测 xinlucity N16R8）必崩，改 `CONFIG_ESPTOOLPY_FLASHMODE_QIO=y`
   即愈（详见 workspace/ESP32-S3-N16R8/docs/ESP32-S3-N16R8-使用经验总结.md §2.1）。

## 全流程命令

```bash
# 编译（在工程目录下；Agent 首选）
bash /d/ELE/tools/esp_ide/bin/idf.sh set-target esp32s3
bash /d/ELE/tools/esp_ide/bin/idf.sh build

# 交互式终端（可用 gcc/gdb/openocd 直接调用，但不能跑 idf.py）
source /d/ELE/tools/esp_ide/bin/env.sh

# 烧录 / 监视 / 擦除（端口在设备管理器确认，S3 内置 USB CDC 一般是 COMx）
bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM7 flash
bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM7 monitor      # Ctrl+] 退出
bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM7 erase-flash

# 调试（S3 内置 USB-JTAG 免探针；外接 ESP-Prog 用 jtag 配置）
bash /d/ELE/tools/esp_ide/bin/idf.sh -p COM7 gdb           # idf.py 托管 openocd+gdb
source /d/ELE/tools/esp_ide/bin/env.sh && openocd -f board/esp32s3-builtin.cfg

# 配置：Agent 优先改 sdkconfig.defaults 后重 build；menuconfig 需交互终端
bash /d/ELE/tools/esp_ide/bin/idf.sh menuconfig
```

## 新建工程

```bash
bash /d/ELE/tools/esp_ide/bin/idf.sh create-project -p <路径> <工程名>
cp -r /d/ELE/tools/esp_ide/v5.5.6/esp-idf/examples/get-started/hello_world <目标路径>
```

标准产物：`main/`、`CMakeLists.txt`、`sdkconfig.defaults`（入 git）；`build/`、`sdkconfig`（不入 git）。

## 目录清单

| 项 | 路径（相对本目录） |
| --- | --- |
| IDF v5.5.6 + 工具链 + venv（自包含） | `v5.5.6/esp-idf/`（工具在 `tools/` 子目录，venv 在 `tools/python/880a203/venv`） |
| EIM 安装器 | `tools/downloads/eim-cli-windows-x64.exe`（v0.23.4） |
| 激活脚本（EIM 生成，权威环境源） | `bin/activate.ps1` |
| cmd 包装（idf.py 唯一正确入口） | `bin/idf-cmd.bat` / `bin/idf.sh` |
| git-bash 交互激活 | `bin/env.sh` |
| 冒烟验证 | `verify/smoke.sh`（编译 esp32s3 hello_world，已 PASS） |

## 增加其他目标芯片

```bash
export NO_PROXY='*' && ./tools/downloads/eim-cli-windows-x64.exe fix \
  --path "D:\\ELE\\tools\\esp_ide\\v5.5.6\\esp-idf" --tool-install-folder-name tools \
  --tool-download-folder-name downloads -m https://dl.espressif.cn/github_assets \
  --pypi-mirror https://mirrors.aliyun.com/pypi/simple -n true
#（fix 默认全量工具；RISC-V 目标 esp32c3/c6/p4 会自动补 riscv32-esp-elf——本已装）
```

## 网络要点（装/更新时）

- IDF git：`git.espressif.com.cn`（官方中国镜像）；工具链：`dl.espressif.cn/github_assets`；
  pip：阿里云；EIM 本体：gh-proxy。
- EIM 的 bookkeeping 在 `tools/eim_idf.json`：`run` 子命令靠其中的 `activationScript` 字段找
  激活脚本（EIM 安装时写入）。**EIM 默认把激活 profile 写到 `C:\Espressif\tools`**——setup.sh
  已用 `--activation-script-path-override` 把它生成到 `bin/`，新机器可自举。
- 框架选型参考：`乐鑫软件开发框架对比_含支持芯片.csv`（ADF/DL/SR/Matter 等均以 IDF 为底座）。
