org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A
%define PML4_ADDRESS 0x1000
%define PDPT_ADDRESS 0x2000
%define PD_ADDRESS   0x3000

; ==========================================
; Point d'entree de Stage 2
; ==========================================

start:
    cli

    xor ax, ax
    mov ds, ax
    mov [boot_drive], dl
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    cld
    sti

    ; Message de demarrage
    mov si, msg_loaded
    call puts

    ; Charger le noyau depuis le disque boot
    mov si, msg_kernel_loading
    call puts

    call load_kernel

    jc kernel_load_error

    mov si, msg_kernel_loaded
    call puts

    ; Verifier le mode 64 bits
    call check_long_mode

    jc start_unsupported

    mov si, msg_supported
    call puts

    ; Charger la GDT
    call load_gdt

    mov si, msg_gdt_loaded
    call puts

    jmp start_continue

start_unsupported:
    mov si, msg_unsupported
    call puts
    
.halt:
    cli
    hlt
    jmp .halt

start_continue:
    mov si, msg_ready
    call puts

    ; Passer en mode protege 32 bits
    call enter_protected_mode

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Chargement du Kernel depuis le disque
; ==========================================

load_kernel:

    mov byte [disk_retries], 3

; ------------------------------------------
; Lire le premier secteur (secteur 18)
; ------------------------------------------

.read_first:

    mov ax, 0x1000
    mov es, ax
    xor bx, bx

    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 18
    mov dh, 0
    mov dl, [boot_drive]

    int 0x13

    jnc .read_second

    call reset_disk

    dec byte [disk_retries]
    jnz .read_first

    stc
    ret

; ------------------------------------------
; Lire les 8 secteurs suivants
; ------------------------------------------

.read_second:

    mov ax, 0x1020
    mov es, ax
    xor bx, bx

    mov ah, 0x02
    mov al, 8
    mov ch, 0
    mov cl, 1
    mov dh, 1
    mov dl, [boot_drive]

    int 0x13

    jnc .success

    call reset_disk

    dec byte [disk_retries]
    jnz .read_second

    stc
    ret

.success:

    clc
    ret


; ==========================================
; Reinitialisation du lecteur
; ==========================================

reset_disk:

    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ret

; ==========================================
; Gestion des erreurs de chargement
; ==========================================

kernel_load_error:

    mov si, msg_kernel_error
    call puts

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Detection du mode long 64 bits
; ==========================================

check_long_mode:

    ; Verifier la disponibilite de CPUID
    pushfd
    pop eax

    mov ecx, eax
    xor eax, 1 << 21

    push eax
    popfd

    pushfd
    pop eax

    push ecx
    popfd

    xor eax, ecx
    test eax, 1 << 21

    jz check_long_mode_unsupported

    ; Verifier les fonctions CPUID etendues
    mov eax, 0x80000000
    cpuid

    cmp eax, 0x80000001
    jb check_long_mode_unsupported

    ; Verifier le bit Long Mode
    mov eax, 0x80000001
    cpuid

    test edx, 1 << 29
    jz check_long_mode_unsupported

    clc
    ret

check_long_mode_unsupported:
    stc
    ret


; ==========================================
; Chargement de la GDT
; ==========================================

load_gdt:
    o32 lgdt [gdt_descriptor]
    ret


; ==========================================
; Fonction d'affichage
; ==========================================

puts:
    push ax
    push bx
    push si

puts_loop:
    lodsb
    test al, al
    jz puts_done

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp puts_loop

puts_done:
    pop si
    pop bx
    pop ax
    ret


boot_drive:
    db 0

disk_retries:
    db 0


; ==========================================
; Suite de stage 2
; ==========================================

; ==========================================
; Messages
; ==========================================

msg_loaded:
    db "BKos: Stage 2 loaded!", ENDL, 0

msg_supported:
    db "BKos: 64-bit CPU supported!", ENDL, 0

msg_unsupported:
    db "BKos: 64-bit CPU not supported!", ENDL, 0

msg_gdt_loaded:
    db "BKos: GDT successfully loaded!", ENDL, 0

msg_ready:
    db "BKos: Multi-sector loading confirmed!", ENDL, 0

msg_kernel_loading:
    db "BKos: Loading kernel...", ENDL, 0

msg_kernel_loaded:
    db "BKos: Kernel loaded successfully!", ENDL, 0

msg_kernel_error:
    db "BKos: Kernel loading failed!", ENDL, 0

msg_extended:
    db "BKos: Extended Stage 2 sector loaded!", ENDL, 0


; ==========================================
; Global Descriptor Table
; ==========================================

align 8

gdt_start:

; Descripteur nul
gdt_null:
    dq 0

; Segment de code 32 bits
gdt_code_32:
    dq 0x00CF9A000000FFFF

; Segment de donnees 32 bits
gdt_data_32:
    dq 0x00CF92000000FFFF

; Segment de code 64 bits
gdt_code_64:
    dq 0x00AF9A000000FFFF

; Segment de donnees 64 bits
gdt_data_64:
    dq 0x00CF92000000FFFF

gdt_end:

; Descripteur de la GDT
gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ==========================================
; Passage en mode protege 32 bits
; ==========================================

enter_protected_mode:

    cli

    ; Activer le bit PE du registre CR0
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    ; Saut lointain vers le segment de code 32 bits
    jmp dword 0x08:protected_mode_entry

; ==========================================
; Mode protege 32 bits
; ==========================================

bits 32

protected_mode_entry:

    ; Initialiser les segments de donnees
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; Initialiser la pile
    mov esp, 0x90000

    ; Effacer l'ecran VGA (80 colonnes x 25 lignes)
    mov edi, 0xB8000
    mov ecx, 80 * 25
    mov ax, 0x0F20
    cld
    rep stosw

    ; Reinitialiser la position d'affichage
    mov edi, 0xB8000

    ; Afficher un message dans la memoire VGA
    mov esi, protected_message

.print:
    lodsb
    test al, al
    jz enter_long_mode

    ; Caractere
    mov [edi], al

    ; Attribut : texte blanc sur fond noir
    mov byte [edi + 1], 0x0F

    add edi, 2
    jmp .print

protected_halt:
    cli

.halt:
    hlt
    jmp .halt

; Message VGA
protected_message:
    db "BKos: Protected mode 32-bit active!", 0

; ==========================================
; Preparation du mode long 64 bits
; ==========================================

enter_long_mode:

    cli

    ; --------------------------------------
    ; 1. Nettoyer les tables de pages
    ; --------------------------------------

    mov edi, PML4_ADDRESS
    mov ecx, 3072 / 4
    xor eax, eax
    cld
    rep stosd

    ; --------------------------------------
    ; 2. Connecter les tables
    ; --------------------------------------

    ; PML4[0] -> PDPT
    mov dword [PML4_ADDRESS], PDPT_ADDRESS | 0x03

    ; PDPT[0] -> PD
    mov dword [PDPT_ADDRESS], PD_ADDRESS | 0x03

    ; PD[0] -> page de 2 Mio
    ; Present + Read/Write + Page Size
    mov dword [PD_ADDRESS], 0x00000083

    ; --------------------------------------
    ; 3. Activer PAE et PSE
    ; --------------------------------------

    mov eax, cr4
    or eax, (1 << 5) | (1 << 4)
    mov cr4, eax

    ; --------------------------------------
    ; 4. Charger l'adresse de PML4
    ; --------------------------------------

    mov eax, PML4_ADDRESS
    mov cr3, eax

    ; --------------------------------------
    ; 5. Activer Long Mode dans EFER
    ; --------------------------------------

    mov ecx, 0xC0000080
    rdmsr

    or eax, (1 << 8)

    wrmsr

    ; --------------------------------------
    ; 6. Activer la pagination
    ; --------------------------------------

    mov eax, cr0
    or eax, (1 << 31)
    mov cr0, eax

    ; --------------------------------------
    ; 7. Saut vers le code 64 bits
    ; --------------------------------------

    jmp 0x18:long_mode_entry

; ==========================================
; Mode long 64 bits
; ==========================================

bits 64

long_mode_entry:

    ; Initialiser les segments de donnees
    mov ax, 0x20
    mov ds, ax
    mov es, ax
    mov ss, ax

    ; Initialiser la pile
    mov rsp, 0x90000

    ; Effacer l'ecran
    mov rdi, 0xB8000
    mov rcx, 80 * 25
    mov ax, 0x0F20
    cld
    rep stosw

    ; Afficher le message
    mov rdi, 0xB8000
    mov rsi, long_mode_message

.long_print:

    lodsb
    test al, al
    jz execute_kernel

    mov [rdi], al
    mov byte [rdi + 1], 0x0F

    add rdi, 2
    jmp .long_print


; ==========================================
; Execution du Kernel C
; ==========================================

execute_kernel:

    ; Copier le Kernel vers 0x100000
    mov rsi, 0x10000
    mov rdi, 0x100000
    mov rcx, 9 * 512

    cld
    rep movsb

    ; Vérifier .rodata dans la mémoire temporaire
    cmp byte [0x11000], 0x42
    jne source_error

    ; Afficher SRC si correct
    mov word [0xB81E0], 0x0F53
    mov word [0xB81E2], 0x0F52
    mov word [0xB81E4], 0x0F43

    jmp source_continue

source_error:
    mov word [0xB81E0], 0x0F45
    mov word [0xB81E2], 0x0F52
    mov word [0xB81E4], 0x0F52

source_continue:

    ; Vérifier le premier octet de .rodata
    cmp byte [0x101000], 0x42
    jne rodata_error

    ; Afficher DATA si la vérification réussit
    mov word [0xB8140], 0x0F44
    mov word [0xB8142], 0x0F41
    mov word [0xB8144], 0x0F54
    mov word [0xB8146], 0x0F41

jmp rodata_continue

rodata_error:
    mov word [0xB8140], 0x0F45
    mov word [0xB8142], 0x0F52
    mov word [0xB8144], 0x0F52

rodata_continue:

    ; Vérifier le premier octet du Kernel
    cmp byte [0x100000], 0x55
    jne kernel_copy_error

    ; Afficher OK sur la troisième ligne
    mov word [0xB8140], 0x0F4F
    mov word [0xB8142], 0x0F4B

    jmp kernel_copy_continue

kernel_copy_error:
    mov word [0xB80A0], 0x0F45
    mov word [0xB80A2], 0x0F52

kernel_copy_continue:

    ; Initialiser la pile
    mov rsp, 0x90000

    ; Message de diagnostic : appel du noyau
    mov word [0xB80A0], 0x0F43
    mov word [0xB80A2], 0x0F41
    mov word [0xB80A4], 0x0F4C
    mov word [0xB80A6], 0x0F4C

    ; Appeler kernel_main()
    mov rax, 0x100000
    call rax

    ; Message si le noyau retourne
    mov word [0xB80A0], 0x0F52
    mov word [0xB80A2], 0x0F45
    mov word [0xB80A4], 0x0F54
    mov word [0xB80A6], 0x0F52

    ; Arret si le Kernel retourne
    jmp long_mode_halt


long_mode_halt:
    cli

.halt:
    hlt
    jmp .halt


long_mode_message:
    db "BKos: Long Mode 64-bit active!", 0