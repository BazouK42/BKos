org 0x7C00
bits 16

%define ENDL 0x0d, 0x0a

start:
    jmp main

; --------------------------------
; Afficher une chaine de caracteres
; DS:SI = adresse de la chaine
; --------------------------------

puts:
    push si
    push ax

.loop:
    lodsb
    or al, al
    jz .done

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp .loop

.done:
    pop ax
    pop si
    ret

; --------------------------------
; Programme principal
; --------------------------------

main:

    ; Initialisation des segments
    mov ax, 0
    mov ds, ax
    mov es, ax

    ; Initialisation de la pile
    mov ss, ax
    mov sp, 0x7C00

    ; Sens de lecture des chaines
    cld

    ; Sauvegarder le lecteur de demarrage
    mov [boot_drive], dl

    ; Afficher un message
    mov si, msg_loading
    call puts

    ; --------------------------------
    ; Lire le deuxieme secteur du disque
    ; --------------------------------

    mov bx, 0x7E00
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]

    int 0x13

    ; Verifier les erreurs
    jc disk_error

    ; Lancer stage2
    jmp 0x0000:0x7E00

disk_error:

    mov si, msg_error
    call puts

.halt:
    hlt
    jmp .halt

; --------------------------------
; Donnees
; --------------------------------

boot_drive: db 0

msg_loading:
    db "BKos: Loading Stage 2...", ENDL, 0

msg_error:
    db "BKos: Disk read error!", ENDL, 0

times 510 - ($ - $$) db 0
dw 0xAA55