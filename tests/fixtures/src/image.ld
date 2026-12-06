/* a process image at BASE: text, read-only data, then data and bss */
ENTRY(fpr_main)
SECTIONS {
  . = BASE;
  .text : { *(.text*) }
  .rodata : { *(.rodata*) *(.srodata*) }
  . = ALIGN(4096);
  .data : { *(.data*) *(.sdata*) }
  .bss : { *(.bss*) *(.sbss*) }
}
