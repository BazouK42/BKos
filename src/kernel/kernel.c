void kernel_main(void) {
    volatile unsigned short* video_memory = (unsigned short*)0xB8000;

    const char* message = "BKos: Kernel 64-bit started!";

    for (int i = 0; message[i] != '\0'; i++) {
        video_memory[i] = (unsigned short)(0x0F00 | message[i]);
    }

    while (1) {
        __asm__ volatile ("hlt");
    }
}