;; sw/.dir-locals.el -- only for files in sw/
;; M-x compile cross-builds the RISC-V program you are editing into ../.build/sw/NAME.elf
((nil . ((eval . (when (and buffer-file-name (string-suffix-p ".c" buffer-file-name))
                   (setq-local compile-command
                               (concat "mkdir -p ../.build/sw && riscv64-linux-gnu-gcc"
                                       " -march=rv32im_zicsr -mabi=ilp32 -mcmodel=medany"
                                       " -ffreestanding -nostdlib -nostartfiles -static -fno-pic -O2"
                                       " -Wl,--no-warn-rwx-segments"
                                       " -T board.ld crt0.S "
                                       (file-name-nondirectory buffer-file-name)
                                       " -o ../.build/sw/"
                                       (file-name-base buffer-file-name)
                                       ".elf")))))))
