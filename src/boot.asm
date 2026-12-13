; Bootloader BIOS 16 bits — exactement 512 octets
org 0x7C00
bits 16

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov si, message

print:
    lodsb
    test al, al
    jz halt
    mov ah, 0x0E
    mov bh, 0
    mov bl, 0x07
    int 0x10
    jmp print

halt:
    hlt
    jmp halt

message:
    db "Hello world!", 0

; Complète le secteur à 510 octets, puis ajoute la signature de démarrage.
times 510 - ($ - $$) db 0
dw 0xAA55
