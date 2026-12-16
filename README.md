# BKos 🖥️

**BKos** is a personal operating system project developed from scratch to explore low-level programming and understand how computers work.

The goal is to build a custom 64-bit operating system, progressively implementing its boot process, kernel and core system components.

> 🚧 **Project status:** Early development — Work in progress.

---

## 📖 About the project

BKos is an experimental operating system built as a learning and development project. It explores computer architecture, assembly language, memory management, hardware interaction and kernel development.

## 🎯 Goals

- [x] Create the GitHub repository.
- [x] Set up the development environment.
- [x] Implement a basic bootloader.
- [x] Load and execute a second boot stage.
- [x] Transition to protected mode 32 bits
- [x] Transition to long mode 64 bits
- [ ] Develop the first kernel.
- [ ] Implement basic screen output.
- [ ] Set up interrupt handling.
- [ ] Implement memory management.
- [ ] Add keyboard input support.
- [ ] Develop a basic filesystem.
- [ ] Implement multitasking.
- [ ] Build a basic command-line interface (CLI).

*These goals will evolve as development progresses.*

## ⚙️ Technical specifications

| Component | Specification |
| --- | --- |
| OS name | BKos |
| Target architecture | x86-64 (64-bit) |
| Target platform | PC |
| Bootloader | Custom, written in NASM |
| Kernel | Custom (planned) |
| Development environment | Windows 11 + WSL |
| Emulator | QEMU |
| Code editor | Visual Studio Code |
| Build system | GNU Make |

## 🛠️ Technologies

- **NASM** — Assembly language and low-level development.
- **C / C++** — Potential languages for future kernel development.
- **Python** — Development tools and automation.
- **QEMU** — Operating system emulation.
- **WSL** — Linux development environment.
- **Git & GitHub** — Version control and collaboration.
- **GNU Make** — Build automation.

## 📂 Project structure

The repository currently contains the bootloader source files and the Makefile. The `build/` directory is generated during compilation and contains the resulting binary files.

```text
BKos/
├── src/
│   └── boot/
│       ├── boot.asm       # First boot stage (boot sector)
│       └── stage2.asm     # Second boot stage
├── build/                 # Generated build files (created by make)
│   ├── boot.bin
│   ├── stage2.bin
│   └── boot_floppy.img
├── Makefile               # Build automation
└── README.md              # Project documentation
```

*This tree describes the current project layout. New directories, such as `kernel/` and `drivers/`, will be added when those components are implemented.*

## 🚀 Getting started

### Requirements

- Windows 11 with WSL
- NASM
- GNU Make
- QEMU
- Git
- Visual Studio Code (recommended)

### Clone the repository

```bash
git clone https://github.com/BazouK42/BKos.git
cd BKos
```

### Build the disk image

From the repository root, run:

```bash
make
```

The build process creates `build/boot_floppy.img`.

### Run in QEMU

```bash
qemu-system-x86_64 \
-drive file=build/boot_floppy.img,format=raw,if=floppy
```

The current boot stages use 16-bit real mode BIOS services. The x86-64 target is the long-term architecture; 64-bit mode has not yet been implemented.

### Clean generated files

```bash
make clean
```

## 🧪 Testing

BKos is tested in QEMU, which allows the boot process to be developed without requiring dedicated hardware.

## 🗺️ Roadmap

| Phase | Objective | Status |
| --- | --- | --- |
| 01 | Development environment | Completed |
| 02 | Basic bootloader and second stage | Completed |
| 03 | Initial kernel | In progress |
| 04 | Hardware interaction | Planned |
| 05 | Memory management | Planned |
| 06 | Filesystem | Planned |
| 07 | Multitasking | Planned |
| 08 | User interface | Planned |

## 🤝 Contributing

BKos is currently a personal learning project. Suggestions, feedback and technical discussions are welcome.

## 📜 License

The project's license has not yet been defined.

---

**BKos — Built from scratch, one instruction at a time.**
