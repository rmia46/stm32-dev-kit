#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Portable STM32 Build & Flash Script (Linux)
# Usage:
#   ./build_and_flash.sh <project_name_or_path> [--build-only]
# Examples:
#   ./build_and_flash.sh OLED
#   ./build_and_flash.sh ../OLED --build-only
# ==============================================================================

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TOOLS_DIR="$ROOT_DIR/tools/linux"

# Prepend portable tools to PATH if present
for sub in arm-gnu-toolchain/bin cmake/bin ninja openocd/bin; do
    if [ -d "$TOOLS_DIR/$sub" ]; then
        PATH="$TOOLS_DIR/$sub:$PATH"
    fi
done
export PATH

if [ $# -lt 1 ]; then
    echo "Usage: $0 <project_name_or_path> [--build-only]"
    echo "Available projects in $ROOT_DIR/projects:"
    ls -1 "$ROOT_DIR/projects" 2>/dev/null || true
    exit 1
fi

ARG="$1"
BUILD_ONLY=false
if [ "${2:-}" = "--build-only" ]; then
    BUILD_ONLY=true
fi

if [ -d "$ROOT_DIR/projects/$ARG" ]; then
    PROJECT_DIR="$ROOT_DIR/projects/$ARG"
elif [ -d "$ARG" ]; then
    PROJECT_DIR="$(cd "$ARG" && pwd)"
else
    echo "Error: Project '$ARG' not found in '$ROOT_DIR/projects' or as a path."
    exit 1
fi

BUILD_DIR="$PROJECT_DIR/build/Debug"

# 1. Configure with CMake if needed
if [ ! -f "$BUILD_DIR/build.ninja" ]; then
    echo "==> Configuring project..."
    cmake -S "$PROJECT_DIR" -B "$BUILD_DIR" -G Ninja \
        -DCMAKE_TOOLCHAIN_FILE="$PROJECT_DIR/cmake/gcc-arm-none-eabi.cmake" \
        -DCMAKE_BUILD_TYPE=Debug
fi

# 2. Compile with Ninja
echo "==> Building project..."
ninja -C "$BUILD_DIR"

ELF_FILE="$(find "$BUILD_DIR" -maxdepth 1 -name "*.elf" | head -n 1)"
if [ -z "$ELF_FILE" ]; then
    echo "Error: No .elf file produced in '$BUILD_DIR'."
    exit 1
fi

HEX_FILE="${ELF_FILE%.elf}.hex"
arm-none-eabi-objcopy -O ihex "$ELF_FILE" "$HEX_FILE"
echo "==> Built: $ELF_FILE"
echo "==> Built: $HEX_FILE"

if [ "$BUILD_ONLY" = true ]; then
    echo "==> Build-only mode complete."
    exit 0
fi

# 3. Flash with OpenOCD
echo "==> Flashing via OpenOCD..."
OPENOCD_ARGS=(-f interface/stlink.cfg -f target/stm32f1x.cfg -c "program \"$ELF_FILE\" verify reset exit")
if [ -d "$TOOLS_DIR/openocd/openocd/scripts" ]; then
    OPENOCD_ARGS=(-s "$TOOLS_DIR/openocd/openocd/scripts" "${OPENOCD_ARGS[@]}")
elif [ -d "$TOOLS_DIR/openocd/scripts" ]; then
    OPENOCD_ARGS=(-s "$TOOLS_DIR/openocd/scripts" "${OPENOCD_ARGS[@]}")
fi

openocd "${OPENOCD_ARGS[@]}"
echo "==> Done!"
