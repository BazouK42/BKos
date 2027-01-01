
org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A

; ==========================================
; Entry point
; ==========================================

start:
    ; Normalize CS
    jmp 0x0000:main

; ==========================================
; Display a string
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
; Main program
; ==========================================

main:
    cli

    ; Initialize the segments
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax

    ; Initialize the stack
    mov sp, 0x7C00

    ; Set the string direction flag
    cld

    sti

    ; Save the boot drive
    mov [boot_drive], dl

    ; Display the message
    mov si, msg_loading
    call puts

; ==========================================
; Read the Stage 2 sectors
; ==========================================

    mov byte [disk_retries], 3

.read_disk:

    ; Load address: 0000:7E00
    xor ax, ax
    mov es, ax
    mov bx, 0x7E00

    ; CHS read parameters
    mov ah, 0x02
    mov al, 16
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]

    int 0x13

    ; Was the read successful?
    jnc .load_success

    ; Reset the disk drive
    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ; Decrease the retry count
    dec byte [disk_retries]
    jnz .read_disk

    jmp disk_error

.load_success:

    ; Start Stage 2
    jmp 0x0000:0x7E00

; ==========================================
; Error handling
; ==========================================

disk_error:
    mov si, msg_error
    call puts

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Data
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
; Boot signature
; ==========================================

times 510 - ($ - $$) db 0
dw 0xAA55
