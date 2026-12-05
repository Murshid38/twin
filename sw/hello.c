/* hello.c -- smallest RISC-V program: no C library, no main().
   crt0.S calls board_main(); returning from it makes crt0 spin forever.
   Once the board has a UART, print through it here. */
void board_main(void);

static volatile unsigned int counter;

void board_main(void)
{
    unsigned int i;
    for (i = 0; i < 10; i++)
        counter += i;
}
