# ==========================================
# Configuration de BKos
# ==========================================

ASM = nasm

SRC_DIR = src
BOOT_DIR = $(SRC_DIR)/boot
KERNEL_DIR = $(SRC_DIR)/kernel
BUILD_DIR = build

CC = x86_64-elf-gcc
LD = x86_64-elf-ld
OBJCOPY = x86_64-elf-objcopy

CFLAGS = -ffreestanding \
         -fno-stack-protector \
         -fno-pic \
         -fno-pie \
         -mno-red-zone \
         -m64 \
         -Wall \
         -Wextra


# ==========================================
# Cibles principales
# ==========================================

.PHONY: all clean

all: $(BUILD_DIR)/boot_floppy.img


# ==========================================
# Creation du dossier build
# ==========================================

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)


# ==========================================
# Compilation du bootloader
# ==========================================

$(BUILD_DIR)/boot.bin: $(BOOT_DIR)/boot.asm | $(BUILD_DIR)
	$(ASM) $< -f bin -o $@


# ==========================================
# Compilation de Stage 2
# ==========================================

$(BUILD_DIR)/stage2.bin: $(BOOT_DIR)/stage2.asm | $(BUILD_DIR)
	$(ASM) $< -f bin -o $@


# ==========================================
# Compilation du Kernel
# ==========================================

$(BUILD_DIR)/kernel.o: $(KERNEL_DIR)/kernel.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@


# ==========================================
# Edition de liens du Kernel
# ==========================================

$(BUILD_DIR)/kernel.elf: $(BUILD_DIR)/kernel.o $(KERNEL_DIR)/linker.ld
	$(LD) -T $(KERNEL_DIR)/linker.ld -o $@ $(BUILD_DIR)/kernel.o


# ==========================================
# Conversion du Kernel en binaire
# ==========================================

$(BUILD_DIR)/kernel.bin: $(BUILD_DIR)/kernel.elf
	$(OBJCOPY) -O binary $< $@


# ==========================================
# Creation de l'image disque
# ==========================================

$(BUILD_DIR)/boot_floppy.img: $(BUILD_DIR)/boot.bin $(BUILD_DIR)/stage2.bin $(BUILD_DIR)/kernel.bin
	@stage2_size=$$(wc -c < $(BUILD_DIR)/stage2.bin); \
	if [ "$$stage2_size" -gt 8192 ]; then \
		echo "ERROR: stage2.bin exceeds 8192 bytes"; \
		exit 1; \
	fi
	@kernel_size=$$(wc -c < $(BUILD_DIR)/kernel.bin); \
	if [ "$$kernel_size" -gt 4608 ]; then \
		echo "ERROR: kernel.bin exceeds 4608 bytes (9 sectors)"; \
		exit 1; \
	fi
	@cp $(BUILD_DIR)/boot.bin $@
	@truncate -s 1440k $@
	@dd if=$(BUILD_DIR)/stage2.bin of=$@ bs=512 seek=1 conv=notrunc status=none
	@dd if=$(BUILD_DIR)/kernel.bin of=$@ bs=512 seek=17 conv=notrunc status=none


# ==========================================
# Nettoyage des fichiers compiles
# ==========================================

clean:
	rm -f $(BUILD_DIR)/*
