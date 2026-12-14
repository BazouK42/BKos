org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A

; ==========================================
; Point d'entree de Stage 2
; ==========================================

start:
    ; Initialiser les registres et la pile
    cli

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    cld
    sti

    ; Afficher le message de confirmation
    mov si, msg_loaded
    call puts

    ; Stage 2 est pret
    mov si, msg_ready
    call puts

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Fonction d'affichage
; DS:SI = adresse de la chaine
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
    db "BKos Stage 2 loaded!", ENDL, 0

msg_ready:
    db "BKos: Stage 2 is ready.", ENDL, 0
