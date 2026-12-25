/* Put the code at address 0, with the startup code first. */
ENTRY(_start)
SECTIONS
{
    . = 0x0;
    .text : {
        *(.text.start)
        *(.text*)
    }
    /DISCARD/ : { *(.comment) *(.riscv.attributes) *(.note*) *(.eh_frame*) }
}
