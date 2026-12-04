# STM32 Modern Embedded Toolchain & Portable Kit

A lightweight, IDE-free STM32 development toolkit powered by **CMake**, **Ninja**, **ARM GNU Toolchain (`arm-none-eabi-gcc`)**, and **OpenOCD**—supporting both **VS Code hardware debugging** and a **zero-install portable USB workflow** for **Linux** and **Windows**.

---

## Repository Structure

| Path | Purpose |
|---|---|
| [`template/`](template/) | VS Code `.vscode/` (`launch.json`, `tasks.json`, `settings.json`), `.clangd`, and Blue Pill 10KB RAM linker script (`STM32F103xx_FLASH.ld`) |
| [`portable/`](portable/) | Zero-install portable build & flash scripts for Linux (`build_and_flash.sh`) and Windows (`build_and_flash.bat`) |
| [`flash.sh`](flash.sh) | Quick Linux CLI build + OpenOCD flash helper for any CMake STM32 project |
| [`docs/vscode_setup.md`](docs/vscode_setup.md) | Full VS Code + CubeMX + Cortex-Debug setup guide and troubleshooting table |
| [`docs/stm32_handbook.pdf`](docs/stm32_handbook.pdf) | 15-page STM32 embedded hardware & memory-mapping reference handbook |

---

## Two Ways to Work

### 1. VS Code + System Toolchain (Daily Dev & Debugging)
Ideal for your main Linux or Windows machine with `clangd` intellisense and `Cortex-Debug` step-by-step debugging.
- Follow the full guide in [`docs/vscode_setup.md`](docs/vscode_setup.md).
- Or flash quickly from the terminal:
  ```bash
  ./flash.sh /path/to/your-stm32-project
  ```

### 2. Portable Zero-IDE Setup (USB Drive / Lab PCs)
Ideal for lab PCs where you cannot install tools or IDEs.
- See [`portable/README.md`](portable/README.md) for toolchain archive links and layout.
- Drop any STM32CubeMX (CMake) project into `portable/projects/` and run:
  - **Linux**: `./portable/build_and_flash.sh <ProjectName>`
  - **Windows**: `portable\build_and_flash.bat <ProjectName>`

---

## Critical STM32F103 (Blue Pill) Reminders
1. **CubeMX Debug Mode**: Always set **SYS → Debug → Serial Wire** before generating code (`No Debug` disables `PA13`/`PA14` SWD pins on boot).
2. **ST-LINK V2 Wiring**: Double-check `SWDIO` and `SWCLK` on the 10-pin header (do not plug into the `SWIM`/`RST` row).
3. **10KB RAM Chips (`STM32F103C6`/`C8` clones)**: Use [`template/STM32F103xx_FLASH.ld`](template/STM32F103xx_FLASH.ld) (`RAM LENGTH = 10K`) if the default 20KB script causes an immediate `HardFault`.
