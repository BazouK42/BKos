# BKos

**A personal x86-64 operating system built from scratch.**

BKos is an experimental operating-system project developed to explore low-level programming, computer architecture, boot processes, and kernel development. It is written primarily in **NASM assembly and C**.

The long-term goal is to build a custom 64-bit operating system, starting from a legacy BIOS bootloader and progressively implementing the core components of an OS.

## BKos in action

![BKos running in QEMU](docs/images/bkos-boot.png)

*BKos successfully booting its first 64-bit C kernel in QEMU.*

> [!WARNING]
> **Development status: early prototype.** BKos currently boots through a custom BIOS bootloader, enters x86-64 long mode, loads a freestanding C kernel, and displays text through VGA text memory. It is not yet a general-purpose or daily-use operating system.

---

## Goals and current progress

**Where we are:** roadmap phases 01–06 are complete. BKos boots all the way to its first 64-bit C kernel. The next major milestone is phase 07 (console and screen management), ideally after the stabilization tasks below.

### Completed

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
- [x] Compile the kernel as a freestanding ELF executable.
- [x] Convert the kernel into a flat binary.
- [x] Load the kernel from Stage 2.
- [x] Load and execute the kernel in 64-bit mode.
- [x] Implement kernel screen output.

### Completed: boot stabilization

- [x] Explicitly enable the A20 line before entering protected mode.
- [x] Halt safely when the CPU does not support long mode.
- [x] Check that Stage 2 and the kernel fit within the sectors loaded by the boot process.
- [x] Zero the kernel's `.bss` section before normal kernel execution.
- [x] Remove temporary diagnostic characters from the screen output.

### Upcoming features

- [ ] Add a console (cursor, newlines, scrolling).
- [ ] Set up interrupt and exception handling.
- [ ] Implement memory management.
- [ ] Add keyboard input support.
- [ ] Develop a basic filesystem.
- [ ] Implement multitasking.
- [ ] Build a basic command-line interface (CLI).

---

## Current capabilities

The current prototype can:

- Boot from a **1.44 MB floppy-disk image** using legacy BIOS.
- Load a custom second-stage bootloader (Stage 2).
- Detect CPU support for CPUID and x86-64 long mode.
- Load a Global Descriptor Table (GDT).
- Transition from 16-bit real mode to 32-bit protected mode.
- Set up initial paging structures and enter 64-bit long mode.
- Read the kernel from the disk image and copy it to its linked address at **1 MiB**.
- Execute the kernel's C entry point, `kernel_main()`.
- Write text to VGA text memory at physical address `0xB8000`.

The kernel is currently a small freestanding C program. It does not yet provide memory management, interrupt or exception handling, keyboard input, device drivers, a filesystem, multitasking, or a command-line interface.

## Boot sequence

The current startup flow is:

```text
Legacy BIOS
    |
    v
Boot sector (16-bit real mode)
    |
    | loads Stage 2
    v
Stage 2 (16-bit real mode)
    |
    | CPU feature checks and GDT setup
    v
Protected mode (32-bit)
    |
    | paging structures and long-mode activation
    v
Long mode (64-bit)
    |
    | load and copy kernel
    v
C kernel: kernel_main()
    |
    v
VGA text output
```

---

## Technical overview

| Component | Current implementation |
|---|---|
| Project name | BKos |
| Target architecture | x86-64 |
| Boot method | Legacy BIOS |
| Boot image | 1.44 MB floppy-disk image |
| Boot sector | Custom 16-bit NASM assembly |
| Second stage | Custom NASM assembly |
| Kernel | Freestanding C, linked at 1 MiB |
| Output | VGA text memory |
| Build system | GNU Make |
| Emulator | QEMU |
| Development environment | Windows 11 with WSL; Linux can also be used |

### Important implementation details

- The boot sector loads **16 sectors** for Stage 2.
- Stage 2 currently reads the kernel as **9 sectors** using BIOS CHS disk access.
- The kernel is linked to physical address `0x100000` and is first loaded into lower memory before being copied to that address.
- The initial paging setup identity-maps the first **2 MiB** of memory using a large page. This is sufficient for the current prototype, but it is not a general memory map.
- The current disk-reading code and QEMU launch command are configured for a standard 1.44 MB floppy image.

These are prototype constraints, not permanent design decisions.

---

## Technologies and tools

- **NASM** — assembles the BIOS boot sector and Stage 2.
- **C** — implementation language for the kernel.
- **x86_64-elf-gcc** — cross-compiler used to build the freestanding kernel.
- **x86_64-elf-ld** — linker used with the kernel linker script.
- **x86_64-elf-objcopy** — converts the linked ELF kernel into a flat binary.
- **GNU Make** — automates the build process.
- **QEMU** — emulates the target machine for testing.
- **WSL / Linux** — build environment.
- **Git and GitHub** — version control and project hosting.
- **Visual Studio Code** — recommended editor.

---

## Project structure

```text
BKos/
├── src/
│   ├── boot/
│   │   ├── boot.asm       # BIOS boot sector
│   │   └── stage2.asm     # Stage 2, CPU setup and kernel loading
│   └── kernel/
│       ├── kernel.c       # C kernel entry point and VGA text output
│       └── linker.ld      # Kernel memory layout and entry point
├── build/                 # Generated build artifacts (not tracked)
├── Makefile               # Build rules
├── .gitignore             # Excludes generated files
├── .gitattribute
├── docs/
    └── images/
        └── bkos-boot.png  # The image you can see at the top of this file
└── README.md
```

The `build/` directory is created locally by Make and is intentionally excluded from Git.

---

## Build and run

The instructions below describe the current workflow in a Linux or WSL terminal, from the repository root.

### Prerequisites

Install or make available in your `PATH`:

- NASM
- GNU Make
- QEMU with x86 system emulation
- The **x86_64-elf** cross-toolchain:
  - `x86_64-elf-gcc`
  - `x86_64-elf-ld`
  - `x86_64-elf-objcopy`
- Standard command-line utilities used by the Makefile, including `dd`, `truncate`, and `wc`
- Git, to clone the repository

The cross-compiler must target `x86_64-elf`; the host system's default GCC is not a substitute for the configured cross-compiler.

### 1. Clone the repository

```bash
git clone https://github.com/BazouK42/BKos.git
cd BKos
```

### 2. Build the disk image

```bash
make
```

On success, the build creates:

```text
build/boot_floppy.img
```

This is a raw 1.44 MB floppy-disk image containing the boot sector, Stage 2, and kernel.

### 3. Run in QEMU

```bash
qemu-system-x86_64 -fda build/boot_floppy.img
```

**Use the floppy-disk option `-fda` for the current image.** The bootloader uses BIOS CHS reads and the image is laid out for a standard 1.44 MB floppy geometry.

### 4. Clean generated files

```bash
make clean
```

This removes the generated files in `build/`. Run `make` again to rebuild the image.

---

## Testing and known limitations

The current prototype has been manually tested in QEMU.

| Area | Current status |
|---|---|
| BIOS boot sector | Tested |
| Stage 2 loading | Tested |
| CPU long-mode capability check | Tested |
| GDT setup | Tested |
| 32-bit protected-mode transition | Tested |
| Paging setup and 64-bit long-mode transition | Tested |
| Kernel disk loading and memory copy | Tested |
| C kernel entry-point execution | Tested |
| VGA text output from C | Tested |

### Known limitations

- **Legacy BIOS only:** UEFI boot is not implemented.
- **QEMU-focused testing:** compatibility with physical hardware has not been established.
- **Fixed kernel size:** Stage 2 currently reads and copies exactly 9 sectors (4,608 bytes) for the kernel. A larger kernel requires updating the loader and disk-image layout.
- **Limited memory mapping:** only the first 2 MiB are identity-mapped by the initial paging setup.
- **No general-purpose OS services yet:** there is no interrupt/exception framework, memory manager, keyboard driver, filesystem, multitasking system, or shell.

A successful QEMU boot demonstrates that the current prototype reaches and executes its C kernel. It does not imply that BKos is complete or suitable for everyday use.

---

## Roadmap

The roadmap reflects the current development stage and may change as the project evolves.

| Phase | Goal | Status |
|---|---|---|
| 01 | Development environment and repository setup | Completed |
| 02 | BIOS boot sector and Stage 2 loading | Completed |
| 03 | CPU detection, GDT and protected mode | Completed |
| 04 | Initial paging and 64-bit long-mode transition | Completed |
| 05 | First freestanding 64-bit C kernel | Completed |
| 06 | Basic VGA text output from the kernel | Completed |
| 07 | Console abstraction and screen management | Planned |
| 08 | Interrupt and exception handling | Planned |
| 09 | Physical memory management | Planned |
| 10 | Keyboard input and basic device drivers | Planned |
| 11 | Filesystem support | Planned |
| 12 | Multitasking | Planned |
| 13 | Basic command-line interface | Planned |

---

## Contributing and feedback

BKos is currently a personal learning project. Bug reports, questions, suggestions, and technical discussions are welcome through [GitHub Issues](https://github.com/BazouK42/BKos/issues).

Please note that the implementation is experimental and may change as development continues.

## License

Copyright © 2026 BazouK42. All rights reserved.

This repository does not grant an open-source license. Reuse, modification, and redistribution are not permitted without prior written permission, except where required or permitted by applicable law and GitHub's Terms of Service.

---

**BKos — Built from scratch, one instruction at a time.**
