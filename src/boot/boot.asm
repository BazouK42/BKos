
org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A

; ==========================================
; Point d'entree
; ==========================================

start:
    ; Normaliser CS
    jmp 0x0000:main

; ==========================================
; Affichage d'une chaine
; DS:SI = adresse de la chaine
; ==========================================

puts:
    push ax
    push bx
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
    pop bx
    pop ax
    ret

; ==========================================
; Programme principal
; ==========================================

main:
    cli

    ; Initialisation des segments
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax

    ; Initialisation de la pile
    mov sp, 0x7C00

    ; Direction des chaines
    cld

    sti

    ; Sauvegarder le lecteur de demarrage
    mov [boot_drive], dl

    ; Afficher le message
    mov si, msg_loading
    call puts

; ==========================================
; Lecture du secteur de Stage 2
; ==========================================

    mov byte [disk_retries], 3

.read_disk:

    ; Adresse de chargement : 0000:7E00
    xor ax, ax
    mov es, ax
    mov bx, 0x7E00

    ; Parametres de lecture CHS
    mov ah, 0x02
    mov al, 16
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]

    int 0x13

    ; Lecture reussie ?
    jnc .load_success

    ; Reinitialiser le lecteur
    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ; Diminuer le nombre de tentatives
    dec byte [disk_retries]
    jnz .read_disk

    jmp disk_error

.load_success:

    ; Lancer Stage 2
    jmp 0x0000:0x7E00

; ==========================================
; Gestion des erreurs
; ==========================================

disk_error:
    mov si, msg_error
    call puts

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Donnees
; ==========================================

boot_drive:
    db 0

disk_retries:
    db 0

msg_loading:
    db "BKos: Loading Stage 2...", ENDL, 0

msg_error:
    db "BKos: Disk read error!", ENDL, 0

; ==========================================
; Signature de demarrage
; ==========================================

times 510 - ($ - $$) db 0
dw 0xAA55
