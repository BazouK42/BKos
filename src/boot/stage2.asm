org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A
%define PML4_ADDRESS 0x1000
%define PDPT_ADDRESS 0x2000
%define PD_ADDRESS   0x3000

; ==========================================
; Stage 2 entry point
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

    ; Startup message
    mov si, msg_loaded
    call puts

    ; Load the kernel from the boot disk
    mov si, msg_kernel_loading
    call puts

    call load_kernel

    jc kernel_load_error

    mov si, msg_kernel_loaded
    call puts

    ; Check for 64-bit mode support
    call check_long_mode

    jc start_unsupported

    ; Enable access to memory above 1 MiB
    call enable_a20

    mov si, msg_supported
    call puts

    ; Load the GDT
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

    ; Enter 32-bit protected mode
    call enter_protected_mode

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Load the kernel from disk
; ==========================================

load_kernel:

    mov byte [disk_retries], 3

; ------------------------------------------
; Read the first sector (sector 18)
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
; Read the next 8 sectors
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
; Reset the disk drive
; ==========================================

reset_disk:

    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ret

; ==========================================
; Handle kernel loading errors
; ==========================================

kernel_load_error:

    mov si, msg_kernel_error
    call puts

.halt:
    cli
    hlt
    jmp .halt

; ==========================================
; Detect 64-bit long mode support
; ==========================================

check_long_mode:

    ; Check whether CPUID is available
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

    ; Check the extended CPUID functions
    mov eax, 0x80000000
    cpuid

    cmp eax, 0x80000001
    jb check_long_mode_unsupported

    ; Check the Long Mode bit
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
; Enable the A20 line
; ==========================================

enable_a20:
    push ax

    ; BIOS method (if supported)
    mov ax, 0x2401
    int 0x15

    ; Fallback method using system control port 0x92
    in al, 0x92
    or al, 00000010b
    and al, 11111110b
    out 0x92, al

    pop ax
    ret


; ==========================================
; Load the GDT
; ==========================================

load_gdt:
    o32 lgdt [gdt_descriptor]
    ret


; ==========================================
; Display function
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
; End of Stage 2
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

; Null descriptor
gdt_null:
    dq 0

; 32-bit code segment
gdt_code_32:
    dq 0x00CF9A000000FFFF

; 32-bit data segment
gdt_data_32:
    dq 0x00CF92000000FFFF

; 64-bit code segment
gdt_code_64:
    dq 0x00AF9A000000FFFF

; 64-bit data segment
gdt_data_64:
    dq 0x00CF92000000FFFF

gdt_end:

; GDT descriptor
gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ==========================================
; Enter 32-bit protected mode
; ==========================================

enter_protected_mode:

    cli

    ; Set the PE bit in CR0
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    ; Far jump to the 32-bit code segment
    jmp dword 0x08:protected_mode_entry

; ==========================================
; 32-bit protected mode
; ==========================================

bits 32

protected_mode_entry:

    ; Initialize the data segments
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; Initialize the stack
    mov esp, 0x90000

    ; Clear the VGA screen (80 columns x 25 rows)
    mov edi, 0xB8000
    mov ecx, 80 * 25
    mov ax, 0x0F20
    cld
    rep stosw

    ; Reset the display position
    mov edi, 0xB8000

    ; Display a message in VGA memory
    mov esi, protected_message

.print:
    lodsb
    test al, al
    jz enter_long_mode

    ; Character
    mov [edi], al

    ; Attribute: white text on a black background
    mov byte [edi + 1], 0x0F

    add edi, 2
    jmp .print

protected_halt:
    cli

.halt:
    hlt
    jmp .halt

; VGA message
protected_message:
    db "BKos: Protected mode 32-bit active!", 0

; ==========================================
; Prepare 64-bit long mode
; ==========================================

enter_long_mode:

    cli

    ; --------------------------------------
    ; 1. Clear the page tables
    ; --------------------------------------

    mov edi, PML4_ADDRESS
    mov ecx, 3072 / 4
    xor eax, eax
    cld
    rep stosd

    ; --------------------------------------
    ; 2. Link the page tables
    ; --------------------------------------

    ; PML4[0] -> PDPT
    mov dword [PML4_ADDRESS], PDPT_ADDRESS | 0x03

    ; PDPT[0] -> PD
    mov dword [PDPT_ADDRESS], PD_ADDRESS | 0x03

    ; PD[0] -> 2 MiB page
    ; Present + Read/Write + Page Size
    mov dword [PD_ADDRESS], 0x00000083

    ; --------------------------------------
    ; 3. Enable PAE and PSE
    ; --------------------------------------

    mov eax, cr4
    or eax, (1 << 5) | (1 << 4)
    mov cr4, eax

    ; --------------------------------------
    ; 4. Load the PML4 address
    ; --------------------------------------

    mov eax, PML4_ADDRESS
    mov cr3, eax

    ; --------------------------------------
    ; 5. Enable Long Mode in EFER
    ; --------------------------------------

    mov ecx, 0xC0000080
    rdmsr

    or eax, (1 << 8)

    wrmsr

    ; --------------------------------------
    ; 6. Enable paging
    ; --------------------------------------

    mov eax, cr0
    or eax, (1 << 31)
    mov cr0, eax

    ; --------------------------------------
    ; 7. Jump to 64-bit code
    ; --------------------------------------

    jmp 0x18:long_mode_entry

; ==========================================
; 64-bit long mode
; ==========================================

bits 64

long_mode_entry:

    ; Initialize the data segments
    mov ax, 0x20
    mov ds, ax
    mov es, ax
    mov ss, ax

    ; Initialize the stack
    mov rsp, 0x90000

    ; Clear the screen
    mov rdi, 0xB8000
    mov rcx, 80 * 25
    mov ax, 0x0F20
    cld
    rep stosw

    ; Display the message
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
; Execute the C kernel
; ==========================================

execute_kernel:

    ; Copy the kernel to 0x100000
    mov rsi, 0x10000
    mov rdi, 0x100000
    mov rcx, 9 * 512

    cld
    rep movsb

    ; The kernel copy is complete.
    ; Initialize the stack before calling C
    mov rsp, 0x90000

    ; Call kernel_main()
    mov rax, 0x100000
    call rax

    ; Halt if the kernel returns
    jmp long_mode_halt


long_mode_halt:
    cli

.halt:
    hlt
    jmp .halt


long_mode_message:
    db "BKos: Long Mode 64-bit active!", 0