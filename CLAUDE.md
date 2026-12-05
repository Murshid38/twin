# Twin: RISC-V computer project

The plan is `RISC-V Computer Project - Twin - Starter Guide.pdf`. Where the guide
says `rvlab/`, read this repo's root (`twin/`). The build system is the user's
Emacs C89 runner (`C-c C-c`, `C-c C-b`, `C-c m ...`); there are no build scripts.

The user is learning C89 and computer architecture from the guide's books. Explain
the reasons behind changes; don't silently rewrite their code.

## Portability: Linux now, Windows later

The project targets Linux (Fedora, GCC, Wayland) only for now. A Windows port
(MSVC, `src/plat/plat_win32.c`) may come later. Nothing should make that port
harder than writing one platform file.

**Your job:** whenever you read, review or write code, or change the repo layout,
check it against the rules below. If something breaks a rule, tell the user, even
if they didn't ask:

- `file:line`, the rule it breaks;
- what would go wrong on Windows/MSVC, concretely;
- the portable alternative.

Report it; don't fix the user's code unless they ask. Code you write yourself
follows these rules from the start.

### Where the rules apply

| Path | Rules |
|---|---|
| `src/core/**` | All rules. This is the code that must port unchanged. |
| `src/rvlab.c` | All rules, except the `_WIN32` / `_POSIX_C_SOURCE` lines at the top and the platform `#include`s. |
| `src/plat/plat_wayland.c` | Exempt: Linux, POSIX and Wayland are its job. Only check that core logic hasn't leaked into it. |
| `sw/` | Exempt: freestanding RISC-V programs built with the GNU cross toolchain. The `.elf` outputs run on any host. |
| `practice/` | Phase 0 exercises that will never be ported. Mention problems as habit notes, briefly. |
| `third_party/` | Not ours. Don't review. |

### C rules (`src/core`, `src/rvlab.c`)

1. **Headers: C89 standard library and our own headers only.** Allowed: `assert.h ctype.h
   errno.h float.h limits.h locale.h math.h setjmp.h signal.h stdarg.h stddef.h stdio.h
   stdlib.h string.h time.h`. Flag everything else, including `unistd.h`, `fcntl.h`,
   `sys/*`, `pthread.h`, `stdint.h`/`stdbool.h` (C99), and `windows.h`. OS access goes
   through `platform.h`.
2. **Functions: C89 only.** `_POSIX_C_SOURCE` in `rvlab.c` makes POSIX functions
   visible in the core, and GCC won't warn. Flag `getline`, `strdup`, `strndup`,
   `strcasecmp`, `snprintf`/`vsnprintf` (C99), `fileno`, `popen`, `mmap`, `open`/`read`/
   `write`/`close`, `usleep`/`sleep`, `clock_gettime`, `gettimeofday`, `random`, `realpath`,
   `alloca`. If in doubt, check K&R 2nd ed. Appendix B; if it's not there, it's not C89.
3. **Binary files: always `"rb"` / `"wb"`.** On Windows, text mode turns `\n` into
   `\r\n` and stops at byte 0x1A. Flag `fopen(..., "r")` or `"w"` on ELF, PPM, test
   vector or any other non-text file.
4. **Exact-width integers: `u32`/`s32`/`u8` from `src/core/types.h`.** Flag `long` or
   `unsigned long` used for a 32- or 64-bit value (64 bits on Linux, 32 on Windows) and
   `long long` (rejected by `-pedantic-errors` anyway). Flag `%lu`/`%ld` used to print
   a `u32`; cast to `unsigned long` explicitly when printing.
5. **Don't read files straight into structs.** `fread(&hdr, sizeof hdr, 1, f)` relies on
   padding and byte order. Read bytes, then assemble fields (`b[0] | b[1] << 8 ...`).
   The same goes for writing.
6. **No bit-fields for layouts that matter** (instruction fields, registers, file
   formats). GCC and MSVC lay out bit-fields differently. Use shifts and masks.
7. **No compiler extensions that `-pedantic-errors` misses:** `__builtin_*`,
   `__attribute__`, `__typeof__`, inline `asm`. These compile cleanly under the runner and
   fail under MSVC.
8. **Don't depend on `char` being signed.** Use `unsigned char`/`u8` for bytes.
9. **No identifiers that Windows headers turn into macros.** These break code that
   comes after `#include <windows.h>` in the unity build: `min`, `max`, `near`, `far`,
   `small`, `interface`, `ERROR`, `IN`, `OUT`, `OPTIONAL`, `DELETE`.
10. **No hardcoded OS paths or OS assumptions in core code:** `/tmp`, `/dev/...`, `$HOME`,
    `~`, shell commands through `system()`.

### Repo layout rules

1. **Only `src/plat/` touches the OS.** The core sees `platform.h` (framebuffer, input
   events, millisecond clock, file read), and the platform file implements it. Flag a new
   OS dependency anywhere else.
2. **One `main()`, in `src/rvlab.c`.** No `WinMain`; Windows will use `main()` too
   (guide section 4).
3. **Tests run from C (`rvlab test`), not from shell scripts.** A bash script that is the
   only way to run tests or prepare data would need rewriting for Windows. Flag new
   `.sh` files and Makefiles that the host program depends on. `sw/` is the exception.
4. **File names must be valid on Windows:** no names that differ only by case, no
   `: * ? " < > |`, and no reserved device names as base names (`con`, `prn`, `aux`,
   `nul`, `com1`-`com9`, `lpt1`-`lpt9`; for example `aux.c` can't exist on Windows).
   No symlinks.
5. **Line endings:** when `tests/` gets files compared byte for byte, suggest a
   `.gitattributes` (for example `* text=auto eol=lf`, `*.bin binary`), so a Windows
   checkout doesn't add `\r`.

### Quick self-check (run when reviewing)

```sh
# non-C89 headers in the core
grep -rnE '#\s*include\s*<' src/core src/rvlab.c | grep -vE '<(assert|ctype|errno|float|limits|locale|math|setjmp|signal|stdarg|stddef|stdio|stdlib|string|time)\.h>'
# binary files opened in text mode
grep -rnE 'fopen\([^)]*"(r|w|a)\+?"' src/core src/rvlab.c
# extensions and width traps
grep -rnE '__builtin_|__attribute__|__typeof__|\basm\b|\blong long\b|\bunsigned long\b' src/core
```

In Emacs, `C-c m f` lists the feature-test macros active in the build.
