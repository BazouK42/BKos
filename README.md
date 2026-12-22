# BKos 🖥️

**BKos** is a personal operating system project built from scratch to explore low-level programming, computer architecture, and how an operating system works.

The long-term goal is to create a custom **x86-64 operating system**, starting with a BIOS boot process and progressively developing a kernel and essential system components.

> 🚧 **Project status:** Early development. The boot process successfully reaches x86-64 long mode and executes its first freestanding C kernel, with basic VGA text output.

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
- A custom kernel convert into a flat binary

The project is still at an early stage. BKos now has a functional first-stage kernel written in C. **However, advanced kernel features such as memory management, interrupt handling, device drivers, filesystem support and a command-line interface have not yet been implemented.**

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
- [x] Load the kernel from Stage 2.
- [x] Implement kernel screen output.
- [x] Compile the kernel as a freestanding ELF executable.
- [x] Convert the kernel into a flat binary.
- [x] Load and execute the kernel in 64-bit mode.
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
| Kernel | 	First freestanding C kernel implemented |
| Development environment | Windows 11 + WSL |
| Emulator | QEMU |
| Code editor | Visual Studio Code |
| Build system | GNU Make |

## 🛠️ Technologies

- **NASM** — Assembly language for the boot sector and Stage 2.
- **C** — Programming language used for the kernel.
- **GCC (x86_64-elf)** — Cross-compiler used to compile the kernel.
- **GNU Binutils** — Provides the linker and binary conversion tools.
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
│   ├── boot/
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
qemu-system-x86_64 -fda build/boot_floppy.img
```

The current image targets a legacy BIOS boot in QEMU. The boot stages begin in 16-bit real mode, then set up the processor and paging before entering 64-bit long mode.

### Clean generated files

```bash
make clean
```

This removes generated files from the local `build/` directory. Run `make` again to rebuild the image.

## 🧪 Testing

The boot process is currently tested in QEMU. QEMU provides an isolated environment to test boot-sector loading and processor-mode transitions without requiring dedicated hardware.

| Test | Result |
|---|---|
| BIOS boot | Passed |
| Stage 2 loading | Passed |
| CPU long-mode detection | Passed |
| Protected mode transition | Passed |
| Long mode transition | Passed |
| Kernel loading | Passed |
| Kernel execution | Passed |
| VGA text output from C | Passed |

These tests confirm that BKos can load and execute its first 64-bit C kernel. The project is still **experimental** and does not yet provide a complete operating-system environment.

## 🗺️ Roadmap

| Phase | Objectif | Statut |
|---|---|---|
| 01 | Development environment and repository | Completed |
| 02 | BIOS boot sector and Stage 2 loading | Completed |
| 03 | CPU detection, GDT and protected mode | Completed |
| 04 | Paging setup and 64-bit long-mode transition | Completed |
| 05 | First 64-bit C kernel | Completed |
| 06 | Basic VGA text output | Completed |
| 07 | Console system and screen management | Planned |
| 08 | Interrupt and exception handling | Planned |
| 09 | Physical memory management | Planned |
| 10 | Keyboard input and basic drivers | Planned |
| 11 | Filesystem | Planned |
| 12 | Multitasking | Planned |
| 13 | Basic command-line interface | Planned |

## 🤝 Contributing and feedback

BKos is currently a personal learning project. Questions, suggestions, bug reports, and technical discussions are welcome through GitHub Issues.

Please keep in mind that the project is experimental and its structure and implementation may change.

## 📜 License

Copyright © 2026 BazouK42. All rights reserved.

No open-source license is granted. Reuse, redistribution and modification are not permitted without prior written permission, except where allowed by applicable law or by GitHub's Terms of Service.

---

**BKos — Built from scratch, one instruction at a time.**
