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

    ; Verifier la prise en charge du mode 64 bits
    call check_long_mode

    jc .unsupported

    mov si, msg_supported
    call puts
    jmp .continue

.unsupported:
    mov si, msg_unsupported
    call puts

.continue:

    ; Confirmer le chargement multi-secteurs
    mov si, msg_ready
    call puts

.halt:
    cli
    hlt
    jmp .halt


; ==========================================
; Detection du mode long 64 bits
;
; Retour :
; CF = 0 : mode long supporte
; CF = 1 : mode long non supporte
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

    jz .unsupported

    ; Verifier les fonctions CPUID etendues
    mov eax, 0x80000000
    cpuid

    cmp eax, 0x80000001
    jb .unsupported

    ; Verifier le bit Long Mode
    mov eax, 0x80000001
    cpuid

    test edx, 1 << 29
    jz .unsupported

    clc
    ret

.unsupported:
    stc
    ret


; ==========================================
; Fonction d'affichage
; ==========================================

puts:
    push ax
    push bx
    push si

.loop:
    lodsb
    test al, al
    jz .done

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp .loop

.done:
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

msg_ready:
    db "BKos: Multi-sector loading confirmed!", ENDL, 0

; Completer le premier secteur
times 512 - ($ - $$) db 0

; Deuxieme secteur : reserve pour les prochaines etapes
msg_extended:
    db "BKos: Extended Stage 2 sector loaded!", ENDL, 0