org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A

start:

    ; Initialisation des segments
    mov ax, 0
    mov ds, ax

    ; Sens de lecture
    cld

    ; Affichage du message
    mov si, msg
    call puts

.halt:
    cli
    hlt
    jmp .halt

; --------------------------------
; Fonction d'affichage
; --------------------------------

puts:

    push ax
    push si

.loop:

    lodsb
    or al, al
    jz .done

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp .loop

.done:

    pop si
    pop ax
    ret

msg:
    db "BKos Stage 2 loaded!", ENDL, 0