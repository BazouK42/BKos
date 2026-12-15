# ==========================================
# Configuration de BKos
# ==========================================

ASM = nasm

SRC_DIR = src
BOOT_DIR = $(SRC_DIR)/boot
KERNEL_DIR = $(SRC_DIR)/kernel
BUILD_DIR = build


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
# Creation de l'image disque
# ==========================================

$(BUILD_DIR)/boot_floppy.img: $(BUILD_DIR)/boot.bin $(BUILD_DIR)/stage2.bin
	@test "$$(wc -c < $(BUILD_DIR)/stage2.bin)" -le 8192 || \
		(echo "ERROR: stage2.bin exceeds 8192 bytes"; exit 1)
	cp $(BUILD_DIR)/boot.bin $@
	truncate -s 1440k $@
	dd if=$(BUILD_DIR)/stage2.bin of=$@ bs=512 seek=1 conv=notrunc status=none


# ==========================================
# Nettoyage des fichiers compiles
# ==========================================

clean:
	rm -f $(BUILD_DIR)/*
