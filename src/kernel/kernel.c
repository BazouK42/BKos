extern unsigned char __bss_start[];
extern unsigned char __bss_end[];

void kernel_main(void) {
    // Initialize the .bss section, which is not included in kernel.bin.
    volatile unsigned char* bss = __bss_start;
    while (bss < __bss_end) {
        *bss = 0;
        bss++;
    }

    volatile unsigned short* video_memory = (unsigned short*)0xB8000;

    // Clear the first VGA text row before displaying the message.
    for (int i = 0; i < 80; i++) {
        video_memory[i] = 0x0F20;
    }

    const char* message = "BKos: Kernel 64-bit started!";

    // Display the kernel message
    for (int i = 0; message[i] != '\0'; i++) {
        video_memory[i] = (unsigned short)(0x0F00 | message[i]);
    }

    // Keep the kernel running
    while (1) {
        
    }
}