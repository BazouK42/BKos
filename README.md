BKos 🖥️

BKos is a personal operating system project, developed from scratch with the goal of understanding how computers work at a low level.

The project aims to build a custom 64-bit operating system, starting with a minimal bootloader and progressively implementing the fundamental components of a modern operating system.

«🚧 Project status: Early development — Work in progress.»

---

📖 About the project

BKos is an experimental operating system designed and developed from the ground up.

The main objective is to learn and explore low-level programming, computer architecture, memory management, hardware interaction and operating system development.

This project is also an opportunity to experiment with assembly language, kernel development and system architecture.

🎯 Goals

- [x] Create the GitHub repository.
- [ ] Set up the development environment.
- [ ] Implement a basic bootloader.
- [ ] Develop the first kernel.
- [ ] Implement basic screen output.
- [ ] Set up interrupt handling.
- [ ] Implement memory management.
- [ ] Add keyboard input support.
- [ ] Develop a basic filesystem.
- [ ] Implement multitasking.
- [ ] Build a basic command-line interface (CLI).

These goals will evolve as development progresses.

⚙️ Technical specifications

Component| Specification
OS Name| BKos
Architecture| x86-64 (64-bit)
Target platform| PC
Bootloader| Custom
Kernel| Custom
Assembly| NASM
Development environment| Windows 11 + WSL
Emulator| QEMU
Code editor| Visual Studio Code

🛠️ Technologies

- NASM — Assembly language and low-level development.
- C / C++ — Planned for kernel development.
- Python — Development tools and automation.
- QEMU — Operating system emulation.
- WSL — Linux development environment.
- Git & GitHub — Version control and collaboration.

📂 Project structure

BKos/
│
├── bootloader/       # Bootloader source code
├── kernel/           # Kernel source code
├── drivers/          # Hardware drivers
├── include/          # Header files
├── tools/            # Development tools and scripts
├── build/            # Compiled files
├── iso/              # Bootable ISO images
│
├── Makefile          # Build automation
└── README.md         # Project documentation

The directory structure is subject to change.

🚀 Getting started

Requirements

To work on BKos, you will need:

- Windows 11
- WSL
- NASM
- QEMU
- Visual Studio Code
- Git

Clone the repository

git clone https://github.com/YOUR_USERNAME/BKos.git
cd BKos

Build and run

Build and execution instructions will be added as the development progresses.

🧪 Testing

BKos is currently under active development.

Testing is performed using QEMU to emulate a 64-bit PC environment without requiring dedicated hardware.

🗺️ Roadmap

Phase| Objective| Status
01| Development environment| Completed
02| Bootloader| In progress
03| Basic kernel| Planned
04| Hardware interaction| Planned
05| Memory management| Planned
06| Filesystem| Planned
07| Multitasking| Planned
08| User interface| Planned

🤝 Contributing

BKos is currently a personal learning project.

Suggestions, feedback and technical discussions are welcome!

📜 License

The project's license has not yet been defined.

---

BKos — Built from scratch, one instruction at a time.
