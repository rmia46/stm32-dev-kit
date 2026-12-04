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

## Automated Tool Download (One Command)

Instead of manually downloading archives (and without bloating Git history with ~1.5 GB of compiler binaries), run the setup script once to populate `tools/`:

### Linux (downloads `linux`, `win`, or `all`)
```bash
./setup_tools.sh linux   # or: ./setup_tools.sh all
```

### Windows (PowerShell)
```powershell
powershell -ExecutionPolicy Bypass -File setup_tools.ps1
```

> **Tip:** Both `build_and_flash` scripts automatically fall back to system-installed tools if `tools/<os>/` is empty—so `./build_and_flash.sh ../OLED` works immediately on your Linux PC right now!

## Creating a Pre-Bundled GitHub Release
Because GitHub rejects individual files >100 MB in Git commits, pre-bundled toolchains belong in **GitHub Releases** (which allow up to 2 GB per asset):
```bash
./setup_tools.sh all
tar -czf stm32-portable-linux.tar.gz build_and_flash.sh README.md projects tools/linux
zip -r stm32-portable-win.zip build_and_flash.bat README.md projects tools/win
gh release create v1.0.0 stm32-portable-linux.tar.gz stm32-portable-win.zip --title "STM32 Portable Kit v1.0.0"
```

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
