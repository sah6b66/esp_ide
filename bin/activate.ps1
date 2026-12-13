param(
    [Parameter(Mandatory=$false)]
    [switch]$e
)

# Capture absolute eim path early (before PATH changes)
$_EimBinPath = (Get-Command eim -ErrorAction SilentlyContinue).Source

$env_var_pairs = @{
    "IDF_TOOLS_PATH" = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools"
    "IDF_COMPONENT_LOCAL_STORAGE_URL" = "file://D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools"
    "IDF_PATH" = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf"
    "ESP_ROM_ELF_DIR" = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-rom-elfs\20260528/"
    "OPENOCD_SCRIPTS" = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\openocd-esp32\v0.12.0-esp32-20260831/openocd-esp32/share/openocd/scripts"
    "IDF_PYTHON_ENV_PATH" = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv"
    "IDF_CCACHE_ENABLE" = "1"
}

function Parse-CMakeVersion {

    $cmakeFile = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\cmake\version.cmake"

    # Check if file exists
    if (-not (Test-Path $cmakeFile)) {
        Write-Error "CMake version file not found at: $cmakeFile"
        return $null
    }

    $major = $null
    $minor = $null
    $patch = $null

    try {
        # Read the file content
        $content = Get-Content $cmakeFile -ErrorAction Stop

        foreach ($line in $content) {
            $line = $line.Trim()

            if ($line -match '^set\(IDF_VERSION_MAJOR') {
                # Extract first number from the line
                if ($line -match '\d+') {
                    $major = $matches[0]
                }
            }
            elseif ($line -match '^set\(IDF_VERSION_MINOR') {
                # Extract first number from the line
                if ($line -match '\d+') {
                    $minor = $matches[0]
                }
            }
            elseif ($line -match '^set\(IDF_VERSION_PATCH') {
                # Extract first number from the line
                if ($line -match '\d+') {
                    $patch = $matches[0]
                }
            }
        }

        # Check if both versions were found
        if ($null -eq $major -or $null -eq $minor) {
            Write-Error "Could not find both major and minor version numbers"
            return $null
        }

        # Return the version (include patch if available)
        if ($null -ne $patch) {
            return "$major.$minor.$patch"
        } else {
            return "$major.$minor"
        }
    }
    catch {
        Write-Error "Failed to read CMake version file: $($_.Exception.Message)"
        return $null
    }
}

$IdfVersion = Parse-CMakeVersion
$IdfVersionMajorMinor = if ($IdfVersion -and $IdfVersion -match '^\d+\.\d+') { $Matches[0] } else { "" }

# Function to print environment variables
function Print-EnvVariables {
    "PATH=D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ccache\4.12.1\ccache-4.12.1-windows-x86_64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\dfu-util\0.11\dfu-util-0.11-win64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-clang\esp-19.1.2_20250312\esp-clang\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-rom-elfs\20260528\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp32ulp-elf\2.38_20240113\esp32ulp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\idf-exe\1.0.3\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ninja\1.12.1\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\openocd-esp32\v0.12.0-esp32-20260831\openocd-esp32\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf-gdb\17.1_20260402\riscv32-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf\esp-14.2.0_20260121\riscv32-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf-gdb\17.1_20260402\xtensa-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf\esp-14.2.0_20260121\xtensa-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts"
    "ESP_IDF_VERSION=$IdfVersionMajorMinor"
    "IDF_VERSION=$IdfVersion"
    "SYSTEM_PATH=D:\ELE\tools\esp_ide\tools\downloads;C:\Users\wangchuntao\bin;C:\Program Files\Git\ucrt64\bin;C:\Program Files\Git\usr\local\bin;C:\Program Files\Git\usr\bin;C:\Program Files\Git\usr\bin;C:\Program Files\Git\ucrt64\bin;C:\Program Files\Git\usr\bin;C:\Users\wangchuntao\bin;D:\ELE\tools\stm32_ide\tools\pyocd-venv\Scripts;C:\Program Files (x86)\NVIDIA Corporation\PhysX\Common;C:\Windows\System32\HWAudioDriverLibs;C:\WINDOWS\system32;C:\WINDOWS;C:\WINDOWS\System32\Wbem;C:\WINDOWS\System32\WindowsPowerShell\v1.0;C:\WINDOWS\System32\OpenSSH;C:\WINDOWS\system32\config\systemprofile\AppData\Local\Microsoft\WindowsApps;C:\Program Files\Git\cmd;C:\Program Files\nodejs;C:\Program Files\lceda-pro;C:\Program Files (x86)\Windows Kits\8.1\Windows Performance Toolkit;C:\Program Files\dotnet;C:\Program Files\Tailscale;C:\Program Files\WireGuard;C:\windows\system32\HWAudioDriver;C:\Program Files\WSL;C:\Users\wangchuntao\scoop\shims;C:\Users\wangchuntao\AppData\Local\Programs\Python\Python312\Scripts;C:\Users\wangchuntao\AppData\Local\Programs\Python\Python312;C:\Users\wangchuntao\AppData\Local\Microsoft\WindowsApps;C:\Users\wangchuntao\AppData\Local\Programs\Microsoft VS Code\bin;C:\Users\wangchuntao\AppData\Local\Programs\Microsoft VS Code\bin\copilot-shim;C:\Users\wangchuntao\AppData\Roaming\npm;D:\software\ffmpeg-9.1-full_build-shared\ffmpeg-9.1-full_build-shared\bin;D:\ELE\tools\stm32_ide\tools\arm-gcc\bin;D:\ELE\tools\stm32_ide\tools\cmake\bin;D:\ELE\tools\stm32_ide\tools\ninja;D:\ELE\tools\stm32_ide\tools\pyocd-venv\Scripts;D:\ELE\tools\mingw64\bin;C:\Program Files\Git\usr\bin\vendor_perl;C:\Program Files\Git\usr\bin\core_perl;D:\ELE\tools\esp_ide\v5.5.6\esp-idf;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools"
    $env_var_pairs.GetEnumerator() | ForEach-Object {
        Write-Host "$($_.Key)=$($_.Value)"
    }
}

function Register-IdfCompletions {
    try {
        # Set env var only for the duration of this call.
        $previous = ${env:_IDF.PY_COMPLETE}
        ${env:_IDF.PY_COMPLETE} = 'powershell_source'

        $completionScript = & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\idf.py" 2>$null | Out-String

        # Restore previous value (or remove if unset).
        if ($null -eq $previous) {
            Remove-Item 'Env:_IDF.PY_COMPLETE' -ErrorAction SilentlyContinue
        } else {
            ${env:_IDF.PY_COMPLETE} = $previous
        }

        if (-not [string]::IsNullOrWhiteSpace($completionScript)) {
            # Evaluate the Register-ArgumentCompleter snippet Click emitted.
            Invoke-Expression $completionScript
            Write-Host "Registered idf.py tab completion (powershell)."
        }
    } catch {
        # Older Click versions don't support powershell_source — silently skip.
    }
}

# If -e parameter is provided, print variables and exit
if ($e) {
    Print-EnvVariables
    return
}

# Set environment variables
$env:ESP_IDF_VERSION = "$IdfVersionMajorMinor"
$env:IDF_VERSION = "$IdfVersion"
$env_var_pairs.GetEnumerator() | ForEach-Object {
    Set-Item -Path "env:$($_.Key)" -Value $_.Value
}

if (Get-Command deactivate -CommandType Function -ErrorAction SilentlyContinue) {
    deactivate
}

# Set system path
$env:PATH = "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ccache\4.12.1\ccache-4.12.1-windows-x86_64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\dfu-util\0.11\dfu-util-0.11-win64;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-clang\esp-19.1.2_20250312\esp-clang\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp-rom-elfs\20260528\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\esp32ulp-elf\2.38_20240113\esp32ulp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\idf-exe\1.0.3\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\ninja\1.12.1\;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\openocd-esp32\v0.12.0-esp32-20260831\openocd-esp32\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf-gdb\17.1_20260402\riscv32-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\riscv32-esp-elf\esp-14.2.0_20260121\riscv32-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf-gdb\17.1_20260402\xtensa-esp-elf-gdb\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\xtensa-esp-elf\esp-14.2.0_20260121\xtensa-esp-elf\bin;D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts;$env:PATH"

# Define the Invoke-idfpy function
function global:Invoke-idfpy {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\idf.py" @args
}

function global:esptool {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\components\esptool_py\esptool\esptool.py" @args
}

function global:esptool.py {
    esptool @args
}

function global:espefuse {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\components\esptool_py\esptool\espefuse.py" @args
}

function global:espefuse.py {
    espefuse @args
}

function global:espsecure {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\components\esptool_py\esptool\espsecure.py" @args
}

function global:espsecure.py {
    espsecure @args
}

function global:otatool.py {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\components\app_update\otatool.py" @args
}

function global:parttool.py {
    & "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\python.exe" "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\components\partition_table\parttool.py" @args
}

# Create an alias for the function
New-Alias -Name idf.py -Value Invoke-idfpy -Force -Scope Global

# Activate your Python environment
. "D:\ELE\tools\esp_ide\v5.5.6\esp-idf\tools\python\880a203\venv\Scripts\Activate.ps1"

Register-IdfCompletions

# Display setup information
Write-Host 'IDF PowerShell Environment'
Write-Host '-------------------------'
Write-Host 'Environment variables set:'
Write-Host "IDF_PATH: $env:IDF_PATH"
Write-Host "IDF_TOOLS_PATH: $env:IDF_TOOLS_PATH"
Write-Host "IDF_PYTHON_ENV_PATH: $env:IDF_PYTHON_ENV_PATH"
Write-Host ''
Write-Host 'Custom commands available:'
Write-Host 'idf.py - Use this to run IDF commands (e.g., idf.py build)'
Write-Host 'esptool.py'
Write-Host 'espefuse.py'
Write-Host 'espsecure.py'
Write-Host 'otatool.py'
Write-Host 'parttool.py'
Write-Host ''
Write-Host 'Python environment activated.'
Write-Host 'You can now use IDF commands and Python tools.'

# Sync selection with eim_idf.json for IDEs (silent on failure)
if ($_EimBinPath) {
    try {
        & $_EimBinPath select "880a203" 2>$null
        if ($LASTEXITCODE -eq 0) { Write-Host "eim select 880a203" }
    } catch {}
}

# Sync component registry in background (output discarded, failures ignored).
# Set EIM_SKIP_REGISTRY_SYNC to any non-empty value to disable.
$_CompoteCmd = if (-not $env:EIM_SKIP_REGISTRY_SYNC) { Get-Command compote -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 }
if ($_CompoteCmd) {
    try {
        $_CompotePsi = New-Object System.Diagnostics.ProcessStartInfo
        $_CompotePsi.FileName = $_CompoteCmd.Source
        # A trailing '\' before the closing quote would escape it in Windows argv parsing.
        # Double the whole trailing '\' run: 2n backslashes before a quote parse as n literal ones,
        # so compote receives the path unchanged (C:\esp\tools\\ stays C:\esp\tools\\, C:\ stays C:\).
        $_CompoteQuote = { param($p) "`"$($p -replace '(\\+)$', '$1$1')`"" }
        $_CompotePsi.Arguments = "registry sync --resolution=latest --recursive --project-dir $(& $_CompoteQuote $env:IDF_PATH) $(& $_CompoteQuote $env:IDF_TOOLS_PATH)"
        $_CompotePsi.UseShellExecute = $false
        $_CompotePsi.CreateNoWindow = $true
        [System.Diagnostics.Process]::Start($_CompotePsi) | Out-Null
    } catch {}
}
Remove-Variable _CompoteCmd, _CompotePsi, _CompoteQuote -ErrorAction SilentlyContinue
