# esp_ide — ESP32（ESP32-S3）AI Agent 开发环境

本仓库是 ESP32 全流程软件开发工具链的**装配与操作知识库**：只包含自建的安装脚本、命令包装
和踩坑经验，不含任何从网络下载的大件（ESP-IDF 源码、工具链、Python venv 等由
`setup.sh` 在新机器上现装，均被 `.gitignore` 排除）。

## 目标与用法

在任意 Windows PC 上，把本仓库交给 AI Agent（或自己手动）执行一条命令，即可复原出与原机
等价的开发环境：

```bash
git clone https://github.com/sah6b66/esp_ide.git <任意目录>/esp_ide
bash <目录>/esp_ide/setup.sh          # 幂等：装过即跳过；强制重装加 --force
```

`setup.sh` 做四件事：下载 EIM 安装器 → 安装 ESP-IDF v5.5.6 + 全部工具链 + Python venv
（官方中国镜像 + pypi 阿里云镜像，并用 `--activation-script-path-override` 把 EIM 的激活
profile 直接生成到 `bin/`）→ 从激活脚本生成 `bin/idf-cmd.bat` → 跑 `verify/smoke.sh`
冒烟（编译 esp32s3 hello_world）。

**自举保障**（曾在另一台机器上翻过车的点，均已闭环）：
- EIM 默认把激活 profile 写到 `C:\Espressif\tools`，与安装目录无关——必须用
  `--activation-script-path-override` 指到本仓库 `bin/`，否则全新机器上收割不到；
- EIM 的 bookkeeping（`tools/eim_idf.json`，记录激活脚本位置、供 `eim run` 使用）由
  `--esp-idf-json-path` 落在本仓库，不依赖 `C:\Espressif`；
- EIM 安装器下载：优先本工作空间的分段下载器，缺失时自动退回 `curl`。

前置条件：Windows + git-bash、可用网络（中国大陆环境已适配镜像与代理）。
装完后 **`verify/smoke.sh` 输出 PASS 即环境可用**。

## 装完之后的日常命令

```bash
bash <目录>/esp_ide/bin/idf.sh build              # 编译（工程目录下）
bash <目录>/esp_ide/bin/idf.sh -p COM7 flash      # 烧录/监视（端口看设备管理器）
source <目录>/esp_ide/bin/env.sh                  # 交互式激活（可直接用 gcc/gdb/openocd）
```

完整命令、新建工程、加目标芯片、调试方法见 [CLAUDE.md](CLAUDE.md)（AI Agent 的操作手册，
人也可读）。硬件级铁律（QIO Flash、PSRAM、引脚、音频链路）沉淀在
`ELE/workspace/<项目>/docs/` 下，不在本仓库。

## 仓库结构

| 文件 | 作用 |
| --- | --- |
| `setup.sh` | 一键安装（新机器唯一入口；幂等） |
| `CLAUDE.md` | 工具链操作手册：命令、铁律（MSYSTEM / NO_PROXY / QIO）、网络要点 |
| `bin/idf.sh` / `bin/idf-cmd.bat` | idf.py 的唯一正确入口（规避 git-bash MSYSTEM 注入） |
| `bin/env.sh` | git-bash 交互激活（从 EIM 的 activate.ps1 收割环境） |
| `verify/smoke.sh` | 冒烟验证（编译 esp32s3 hello_world） |
| `乐鑫软件开发框架对比_含支持芯片.csv` | 框架选型参考（ADF/DL/SR/Matter 均以 IDF 为底座） |

以下由 `setup.sh` 生成/下载，**不入库**（`.gitignore` 已排除）：
`v5.5.6/`（IDF+工具链+venv，约数 GB）、`tools/`（EIM 本体与 bookkeeping）、
`bin/activate.ps1`（EIM 生成）、`bin/idf-cmd.bat`（生成物，含本机绝对路径）、`temp/`。

## 三条铁律（沿用 CLAUDE.md，出错先对照）

1. idf.py 只能经 `bin/idf.sh` 或 `bin/idf-cmd.bat` 执行（MSYSTEM 注入问题）。
2. EIM/pip/下载类工具前必须 `NO_PROXY='*'`（系统代理会劫持请求）。
3. ESP32-S3 八线 PSRAM 启动即崩（死在 "Multicore app"）→ 先查 Flash 模式，改
   `CONFIG_ESPTOOLPY_FLASHMODE_QIO=y`。
