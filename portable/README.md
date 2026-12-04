# STM32 Portable Build & Flash Setup (Linux + Windows)

A zero-IDE, cross-platform portable workspace for building and flashing STM32CubeMX CMake projects using **ARM GCC + CMake + Ninja + OpenOCD**.

## Directory Layout

```text
STM32_Portable/
├── tools/
│   ├── linux/
│   │   ├── arm-gnu-toolchain/   # Extract Arm GNU Toolchain (x86_64-arm-none-eabi) here
│   │   ├── cmake/               # Extract CMake (linux-x86_64) here
│   │   ├── ninja/               # Place `ninja` binary here
│   │   └── openocd/             # Extract xPack OpenOCD (linux-x64) here
│   └── win/
│       ├── arm-gnu-toolchain/   # Extract Arm GNU Toolchain (mingw-w64-x86_64-arm-none-eabi) here
│       ├── cmake/               # Extract CMake (windows-x86_64) here
│       ├── ninja/               # Place `ninja.exe` here
│       └── openocd/             # Extract xPack OpenOCD (win32-x64) here
├── projects/                    # Drop any STM32CubeMX (CMake) project folder here
├── build_and_flash.sh           # Linux build & flash launcher
├── build_and_flash.bat          # Windows build & flash launcher
└── README.md
```

## Where to Download Portable Tools (No Installers)

1. **Arm GNU Toolchain** (`arm-none-eabi-gcc`, `objcopy`):
   - https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads
   - Linux: `arm-gnu-toolchain-*-x86_64-arm-none-eabi.tar.xz`
   - Windows: `arm-gnu-toolchain-*-mingw-w64-x86_64-arm-none-eabi.zip`
2. **CMake**:
   - https://cmake.org/download/ (`.tar.gz` for Linux, `.zip` for Windows)
3. **Ninja**:
   - https://github.com/ninja-build/ninja/releases (`ninja-linux.zip`, `ninja-win.zip`)
4. **OpenOCD**:
   - https://github.com/xpack-dev-tools/openocd-xpack/releases (`linux-x64.tar.gz`, `win32-x64.zip`)

> **Tip:** Both scripts automatically fall back to system-installed tools if `tools/<os>/` is empty—so `./build_and_flash.sh ../OLED` works immediately on your Linux PC right now!

## Usage

### Linux
```bash
# Build & flash a project inside projects/
./build_and_flash.sh MyProject

# Or point to an existing project anywhere on disk (build only)
./build_and_flash.sh ../OLED --build-only
```

### Windows
```bat
REM Build & flash a project inside projects\
build_and_flash.bat MyProject

REM Build only
build_and_flash.bat ..\OLED --build-only
```

> **Windows ST-LINK Driver Note:** Lab PCs with STM32 ST-LINK Utility or STM32CubeProgrammer already have the ST-LINK USB driver. On a fresh Windows PC, install the ST-LINK driver once (or use Zadig → WinUSB).
