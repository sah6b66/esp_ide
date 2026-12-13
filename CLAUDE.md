# ESP32 开发环境（ESP-IDF v5.5 + xtensa-esp-elf + OpenOCD）

本目录是 ESP32（重点 **ESP32-S3**）全流程软件开发工具链宿主，位于 `D:\ELE\tools\esp_ide`。
ESP-IDF v5.5.6 源码在 `esp-idf/`，工具链/Python venv 在 `tools/`（均不入 git，由 `setup.sh` 安装）。

## 新环境初始化（幂等，可重复运行）

```bash
bash setup.sh     # 克隆 IDF(gh-proxy) → 装 esp32s3 工具链(dl.espressif.com) → 冒烟验证
```

## 环境激活（每个新终端一次）

```bash
source /d/ELE/tools/esp_ide/bin/env.sh    # 激活后 idf.py / xtensa-esp-elf-gcc / openocd 直接可用
```

一次性执行（不想 source 时，每次多 ~2s 激活开销）：

```bash
bash /d/ELE/tools/esp_ide/bin/idf.sh build
```

## 全流程命令（在工程目录下）

```bash
idf.py set-target esp32s3              # 设定目标芯片（首次）
idf.py menuconfig                       # 交互配置（Agent 场景优先改 sdkconfig.defaults 后重 build）
idf.py build                            # 编译（产物: build/<工程>.bin + bootloader + 分区表）
idf.py -p COM7 flash                    # 烧录（端口用 设备管理器 或 idf.py 可自动探测）
idf.py -p COM7 monitor                  # 串口监视（Ctrl+] 退出）
idf.py -p COM7 flash monitor            # 烧录并监视
idf.py -p COM7 erase-flash              # 全片擦除

# 调试（二选一）
idf.py -p COM7 gdb                      # 方式A: idf.py 托管 openocd + gdb（TUI）
openocd -f board/esp32s3-builtin.cfg    # 方式B: 手动起 gdbserver，另开 xtensa-esp32s3-elf-gdb
                                       #   S3 内置 USB-JTAG 免探针；外接 ESP-Prog 用 jtag.cfg
```

## 新建工程

```bash
idf.py create-project -p <路径> <工程名>          # 空白骨架
cp -r $IDF_PATH/examples/get-started/hello_world <目标路径>   # 从官方示例起步
```

工程目录标准产物：`main/`（应用代码）、`CMakeLists.txt`、`sdkconfig`（生成）、`sdkconfig.defaults`（入 git 的配置基线）、`build/`（不入 git）。

## 工具清单（实际位置）

| 工具 | 路径（相对本目录） |
| --- | --- |
| ESP-IDF v5.5.6 框架源码 | `esp-idf/` |
| xtensa-esp-elf GCC（含 gdb） | `tools/tools/xtensa-esp-elf/` |
| OpenOCD（esp32 版，调试） | `tools/tools/openocd-esp32/` |
| IDF Python venv（esptool/idf.py） | `tools/python_env/` |
| 环境激活 | `bin/env.sh`（git-bash）/ `bin/idf.sh`（一次性包装） |
| 冒烟验证 | `verify/smoke.sh`（编译 esp32s3 hello_world） |

## 增加其他目标芯片

```bash
export IDF_TOOLS_PATH=D:/ELE/tools/esp_ide/tools
cd esp-idf && cmd //c "install.bat esp32 esp32c3"   # 按需：esp32/esp32c3/esp32c6/esp32p4(RISC-V)...
```

## 本机注意事项

- GitHub 一律走 `https://gh-proxy.com/` 前缀（IDF 子模块已配 git url 重写）
- pip 用阿里云镜像（setup.sh 已注入 PIP_INDEX_URL）
- 路径不含中文/空格；ESP32-S3 烧录端口在设备管理器确认（内置 USB CDC 一般是 COMx）
- 框架选型参考：`乐鑫软件开发框架对比_含支持芯片.csv`（ADF/DL/SR/Matter 等均以 IDF 为底座，按需作组件引入）
