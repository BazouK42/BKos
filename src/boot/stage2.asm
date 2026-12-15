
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

    ; Message du premier secteur
    mov si, msg_loaded
    call puts

    mov si, msg_ready
    call puts

    ; Message situe dans le deuxieme secteur
    mov si, msg_extended
    call puts

.halt:
    cli
    hlt
    jmp .halt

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
; Messages du premier secteur
; ==========================================

msg_loaded:
    db "BKos Stage 2 loaded!", ENDL, 0

msg_ready:
    db "BKos: Stage 2 is ready.", ENDL, 0

; Completer le premier secteur jusqu'a 512 octets
times 512 - ($ - $$) db 0

; ==========================================
; Deuxieme secteur
; ==========================================

msg_extended:
    db "BKos: Multi-sector loading confirmed!", ENDL, 0
