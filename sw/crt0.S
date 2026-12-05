/* crt0.S -- reset entry: set a stack, call board_main(), then spin. */
    .section .text.init
    .globl _start
_start:
    la   sp, __stack_top
    call board_main
1:  j    1b
