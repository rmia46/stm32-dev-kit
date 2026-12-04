#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Automated Portable Toolchain Downloader (Linux & Windows archives)
# Downloads & extracts:
#   - xPack ARM GNU GCC (arm-none-eabi-gcc 15.2.1-1.1)
#   - CMake (4.5.1)
#   - Ninja (1.13.2)
#   - xPack OpenOCD (0.12.0-7)
#
# Usage:
#   ./setup_tools.sh [linux|win|all]   (default: linux)
# ==============================================================================

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TARGET="${1:-linux}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

GCC_VER="15.2.1-1.1"
CMAKE_VER="4.5.1"
NINJA_VER="v1.13.2"
OPENOCD_VER="0.12.0-7"

install_linux() {
    local dest="$ROOT_DIR/tools/linux"
    echo "==> Downloading Linux portable tools..."

    mkdir -p "$dest/arm-gnu-toolchain" "$dest/cmake" "$dest/ninja" "$dest/openocd"

    curl -fL "https://github.com/xpack-dev-tools/arm-none-eabi-gcc-xpack/releases/download/v${GCC_VER}/xpack-arm-none-eabi-gcc-${GCC_VER}-linux-x64.tar.gz" -o "$TMP_DIR/gcc.tar.gz"
    tar -xzf "$TMP_DIR/gcc.tar.gz" -C "$dest/arm-gnu-toolchain" --strip-components=1

    curl -fL "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VER}/cmake-${CMAKE_VER}-linux-x86_64.tar.gz" -o "$TMP_DIR/cmake.tar.gz"
    tar -xzf "$TMP_DIR/cmake.tar.gz" -C "$dest/cmake" --strip-components=1

    curl -fL "https://github.com/ninja-build/ninja/releases/download/${NINJA_VER}/ninja-linux.zip" -o "$TMP_DIR/ninja.zip"
    unzip -oq "$TMP_DIR/ninja.zip" -d "$dest/ninja"
    chmod +x "$dest/ninja/ninja"

    curl -fL "https://github.com/xpack-dev-tools/openocd-xpack/releases/download/v${OPENOCD_VER}/xpack-openocd-${OPENOCD_VER}-linux-x64.tar.gz" -o "$TMP_DIR/openocd.tar.gz"
    tar -xzf "$TMP_DIR/openocd.tar.gz" -C "$dest/openocd" --strip-components=1

    echo "==> Linux portable tools installed in $dest"
}

unzip_strip_one() {
    local zipfile="$1"
    local target="$2"
    local stage="$TMP_DIR/stage_$(basename "$target")"
    rm -rf "$stage"
    mkdir -p "$stage" "$target"
    unzip -oq "$zipfile" -d "$stage"
    local top
    top="$(find "$stage" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
    cp -a "$top"/. "$target"/
}

install_win() {
    local dest="$ROOT_DIR/tools/win"
    echo "==> Downloading Windows portable tools..."

    mkdir -p "$dest/arm-gnu-toolchain" "$dest/cmake" "$dest/ninja" "$dest/openocd"

    curl -fL "https://github.com/xpack-dev-tools/arm-none-eabi-gcc-xpack/releases/download/v${GCC_VER}/xpack-arm-none-eabi-gcc-${GCC_VER}-win32-x64.zip" -o "$TMP_DIR/gcc-win.zip"
    unzip_strip_one "$TMP_DIR/gcc-win.zip" "$dest/arm-gnu-toolchain"

    curl -fL "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VER}/cmake-${CMAKE_VER}-windows-x86_64.zip" -o "$TMP_DIR/cmake-win.zip"
    unzip_strip_one "$TMP_DIR/cmake-win.zip" "$dest/cmake"

    curl -fL "https://github.com/ninja-build/ninja/releases/download/${NINJA_VER}/ninja-win.zip" -o "$TMP_DIR/ninja-win.zip"
    unzip -oq "$TMP_DIR/ninja-win.zip" -d "$dest/ninja"

    curl -fL "https://github.com/xpack-dev-tools/openocd-xpack/releases/download/v${OPENOCD_VER}/xpack-openocd-${OPENOCD_VER}-win32-x64.zip" -o "$TMP_DIR/openocd-win.zip"
    unzip_strip_one "$TMP_DIR/openocd-win.zip" "$dest/openocd"

    echo "==> Windows portable tools installed in $dest"
}

case "$TARGET" in
    linux) install_linux ;;
    win)   install_win ;;
    all)   install_linux; install_win ;;
    *)
        echo "Usage: $0 [linux|win|all]"
        exit 1
        ;;
esac
