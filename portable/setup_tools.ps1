# ==============================================================================
# Automated Portable Toolchain Downloader (Windows PowerShell)
# Run: powershell -ExecutionPolicy Bypass -File portable\setup_tools.ps1
# ==============================================================================

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Dest = Join-Path $RootDir "tools\win"
$Tmp = Join-Path $env:TEMP ("stm32_tools_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

$GccVer = "15.2.1-1.1"
$CmakeVer = "4.5.1"
$NinjaVer = "v1.13.2"
$OpenOcdVer = "0.12.0-7"

function Install-ZipStripOne {
    param([string]$Url, [string]$OutDir)
    $ZipPath = Join-Path $Tmp "pkg.zip"
    $Stage = Join-Path $Tmp "stage"
    if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
    New-Item -ItemType Directory -Path $Stage, $OutDir -Force | Out-Null

    Write-Host "Downloading $Url..."
    Invoke-WebRequest -Uri $Url -OutFile $ZipPath
    Expand-Archive -Path $ZipPath -DestinationPath $Stage -Force
    $Top = Get-ChildItem -Path $Stage -Directory | Select-Object -First 1
    Copy-Item -Path (Join-Path $Top.FullName "*") -Destination $OutDir -Recurse -Force
    Remove-Item $ZipPath -Force
}

try {
    Install-ZipStripOne "https://github.com/xpack-dev-tools/arm-none-eabi-gcc-xpack/releases/download/v$GccVer/xpack-arm-none-eabi-gcc-$GccVer-win32-x64.zip" (Join-Path $Dest "arm-gnu-toolchain")
    Install-ZipStripOne "https://github.com/Kitware/CMake/releases/download/v$CmakeVer/cmake-$CmakeVer-windows-x86_64.zip" (Join-Path $Dest "cmake")

    $NinjaZip = Join-Path $Tmp "ninja-win.zip"
    $NinjaDir = Join-Path $Dest "ninja"
    New-Item -ItemType Directory -Path $NinjaDir -Force | Out-Null
    Write-Host "Downloading Ninja $NinjaVer..."
    Invoke-WebRequest -Uri "https://github.com/ninja-build/ninja/releases/download/$NinjaVer/ninja-win.zip" -OutFile $NinjaZip
    Expand-Archive -Path $NinjaZip -DestinationPath $NinjaDir -Force

    Install-ZipStripOne "https://github.com/xpack-dev-tools/openocd-xpack/releases/download/v$OpenOcdVer/xpack-openocd-$OpenOcdVer-win32-x64.zip" (Join-Path $Dest "openocd")

    Write-Host "==> Windows portable tools installed in $Dest"
} finally {
    if (Test-Path $Tmp) { Remove-Item $Tmp -Recurse -Force }
}
