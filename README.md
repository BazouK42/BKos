# BKos 🖥️

**BKos** is a personal operating system project built from scratch to explore low-level programming, computer architecture, and how an operating system works.

The long-term goal is to create a custom **x86-64 operating system**, starting with a BIOS boot process and progressively developing a kernel and essential system components.

> 🚧 **Project status:** Early development. The boot process currently reaches x86-64 long mode; kernel development has not started yet.

---

## 📖 About the project

BKos is an experimental operating system and a learning project. It is developed incrementally, with an emphasis on understanding each stage of the boot process rather than relying on an existing operating-system kernel.

The current boot sequence includes:

- A custom BIOS boot sector written in NASM.
- A second-stage loader (Stage 2), loaded from the disk image.
- CPU capability detection, including long-mode support.
- A Global Descriptor Table (GDT).
- A transition from 16-bit real mode to 32-bit protected mode.
- Paging setup and a transition to 64-bit long mode.
- Basic text output to VGA text memory for the mode-transition tests.

The project is still at an early stage. There is **no kernel, command-line interface, filesystem, or general-purpose hardware driver support yet**.

## 🎯 Current progress and goals

- [x] Set up the development environment and GitHub repository.
- [x] Create a custom BIOS boot sector.
- [x] Load and execute a second boot stage.
- [x] Load multiple sectors for Stage 2.
- [x] Detect CPU support for x86-64 long mode.
- [x] Create and load a Global Descriptor Table (GDT).
- [x] Enter 32-bit protected mode.
- [x] Set up initial paging structures.
- [x] Enter 64-bit long mode.
- [x] Create the first kernel.
- [ ] Load the kernel from Stage 2.
- [ ] Implement kernel screen output.
- [ ] Set up interrupt handling.
- [ ] Implement memory management.
- [ ] Add keyboard input support.
- [ ] Develop a basic filesystem.
- [ ] Implement multitasking.
- [ ] Build a basic command-line interface (CLI).

*The roadmap may change as the project develops.*

## ⚙️ Technical specifications

| Component | Current choice |
| --- | --- |
| OS name | BKos |
| Target architecture | x86-64 |
| Boot method | Legacy BIOS |
| Bootloader | Custom, written in NASM |
| Second stage | Custom Stage 2, written in NASM |
| Kernel | Planned; not implemented yet |
| Development environment | Windows 11 + WSL |
| Emulator | QEMU |
| Code editor | Visual Studio Code |
| Build system | GNU Make |

## 🛠️ Technologies

- **NASM** — Assembly language for the boot sector and Stage 2.
- **C** — Planned language for kernel development.
- **GNU Make** — Build automation.
- **QEMU** — System emulation and testing.
- **WSL** — Linux development environment on Windows.
- **Git & GitHub** — Version control and project hosting.
- **Visual Studio Code** — Code editor.

## 📂 Project structure

Current source layout:

```text
BKos/
├── src/
│   └── boot/
│   │   ├── boot.asm       # BIOS boot sector
│   │   └── stage2.asm     # Second-stage loader and CPU mode setup
│   └── kernel/
│       ├── kernel.c       # Kernel source
│       └── linker.ld      # Kernel linker script
├── build/                 # Generated locally by make; not tracked by Git
├── Makefile               # Build automation
├── .gitignore             # Excludes generated build files
└── README.md              # Project documentation
```

The `build/` directory is generated during compilation and is intentionally excluded from version control.

## 🚀 Getting started

### Requirements

The current build and emulator workflow uses:

- Windows 11 with WSL, or a Linux environment.
- NASM.
- GNU Make.
- QEMU with x86 system emulation.
- Git.

Visual Studio Code is recommended but not required.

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

The build process creates the bootable floppy disk image:

```text
build/boot_floppy.img
```

### Run in QEMU

```bash
qemu-system-x86_64 \
  -drive file=build/boot_floppy.img,format=raw,if=floppy
```

The current image targets a legacy BIOS boot in QEMU. The boot stages begin in 16-bit real mode, then set up the processor and paging before entering 64-bit long mode.

### Clean generated files

```bash
make clean
```

This removes generated files from the local `build/` directory. Run `make` again to rebuild the image.

## 🧪 Testing

The boot process is currently tested in QEMU. QEMU provides an isolated environment to test boot-sector loading and processor-mode transitions without requiring dedicated hardware.

The successful long-mode message confirms that the current prototype reaches 64-bit mode. It does **not** mean that a complete operating-system kernel is available yet.

## 🗺️ Roadmap

| Phase | Objective | Status |
| --- | --- | --- |
| 01 | Development environment and repository | Completed |
| 02 | BIOS boot sector and Stage 2 loading | Completed |
| 03 | CPU detection, GDT and protected mode | Completed |
| 04 | Paging setup and 64-bit long-mode transition | Completed |
| 05 | First 64-bit kernel | In progress |
| 06 | Kernel output and basic console | Planned |
| 07 | Interrupt and exception handling | Planned |
| 08 | Physical and virtual memory management | Planned |
| 09 | Keyboard input and basic drivers | Planned |
| 10 | Filesystem | Planned |
| 11 | Multitasking | Planned |
| 12 | Basic command-line interface | Planned |

## 🤝 Contributing and feedback

BKos is currently a personal learning project. Questions, suggestions, bug reports, and technical discussions are welcome through GitHub Issues.

Please keep in mind that the project is experimental and its structure and implementation may change.

## 📜 License

Copyright © 2026 BazouK42. All rights reserved.

No open-source license is granted. Reuse, redistribution and modification are not permitted without prior written permission, except where allowed by applicable law or by GitHub's Terms of Service.

---

**BKos — Built from scratch, one instruction at a time.**
