@echo off
rem 由 bin/gen 命令从 activate.ps1 自动生成，勿手改
set "MSYSTEM="
set "ESP_IDF_VERSION=5.5"
set "IDF_VERSION=5.5.6"
set "IDF_COMPONENT_LOCAL_STORAGE_URL=file://D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools"
set "OPENOCD_SCRIPTS=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\openocd-esp32\v0.12.0-esp32-20260831/openocd-esp32/share/openocd/scripts"
set "IDF_TOOLS_PATH=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools"
set "ESP_ROM_ELF_DIR=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-rom-elfs\20260528/"
set "IDF_PATH=D:\ELE\tools\esp_ide\v5.5.6\esp-idf"
set "IDF_PYTHON_ENV_PATH=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv"
set "IDF_CCACHE_ENABLE=1"
set "PATH=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ccache\4.12.1\ccache-4.12.1-windows-x86_64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\dfu-util\0.11\dfu-util-0.11-win64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-clang\esp-19.1.2_20250312\esp-clang\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-rom-elfs\20260528\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp32ulp-elf\2.38_20240113\esp32ulp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\idf-exe\1.0.3\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ninja\1.12.1\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\openocd-esp32\v0.12.0-esp32-20260831\openocd-esp32\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf-gdb\17.1_20260402\riscv32-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf\esp-14.2.0_20260121\riscv32-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf-gdb\17.1_20260402\xtensa-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf\esp-14.2.0_20260121\xtensa-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts;%PATH%"
"%IDF_PYTHON_ENV_PATH%\Scripts\python.exe" "%IDF_PATH%\tools\idf.py" %*
