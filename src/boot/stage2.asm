org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A

; ==========================================
; Point d'entree de Stage 2
; ==========================================

start:
    cli

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    cld
    sti

    ; Message de demarrage
    mov si, msg_loaded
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


; Completer le premier secteur
times 512 - ($ - $$) db 0

; ==========================================
; Deuxieme secteur
; ==========================================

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
    jz protected_halt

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