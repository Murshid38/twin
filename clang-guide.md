# Clang toolbox for Twin (terminal only)

GCC stays the only compiler in the Emacs runner. This file covers the tools that
come with clang/LLVM, typed by hand in a terminal when you want a second opinion.
None of it touches `~/.emacs`.

> **Status (2026-12-20):** clang 23.1.6 is installed. Every compiler flag in this file
> has been run on a small example. Those examples, with their real output, are in
> `flags.pdf` sections 9 to 13. The smoke test in section 2 passes, and so do the
> llvm-mca, llvm-objdump and ignore-list commands. Still **not run**: anything that
> needs `src/` (it doesn't exist yet), `clang-tidy` and `scan-build` (their packages
> aren't installed), and `lld` linking. Those lines keep their **(check)** mark.

Contents

1. Ground rules
2. Install and smoke test
3. A second compiler's warnings
4. Clang static analyzer and clang-tidy
5. Fuzzing with libFuzzer
6. MemorySanitizer
7. Sanitizers GCC doesn't have
8. Source-based coverage (llvm-cov)
9. Seeing what the compiler did
10. RISC-V with clang
11. llvm-mca: cycles, throughput, ports
12. clang-format (read-only use)
13. Deliberately left out
14. Quick reference

---

## 1. Ground rules

- **The runner is unaffected.** `~/.emacs` sets `my-c89-cc` to `"gcc"`, and Fedora's
  `cc` stays GCC, so `C-c C-c` and every `C-c m` key build exactly as before.
- **All clang output goes to `.build/clang/`.** `.build` is already in `.gitignore`.
- **Don't paste the runner's warning list into clang.** Several of its flags are
  GCC-only (`-Wlogical-op`, `-Wduplicated-cond`, `-Wduplicated-branches`,
  `-Wjump-misses-init`, `-Wcast-align=strict`, `-Wformat-overflow=2`,
  `-Wformat-truncation=2`, `-Wstringop-overflow=4`, `-Wtrivial-auto-var-init`), and
  clang would answer each with `warning: unknown warning option`. Section 3 has a
  clang list.
- **Build `rvlab` once with `C-c C-c` first.** That runs `wayland-scanner`, which
  writes the protocol files into `.build/gen/`. Clang needs that header to compile
  `src/rvlab.c` (unity build: it includes `plat_wayland.c`).
- **Until `src/` exists,** try each tool on a small file of your own, such as a
  Phase 0 exercise.

Set these once per terminal (they're gone when the terminal closes):

```sh
cd ~/Projects/twin
mkdir -p .build/clang .build/fuzz
GEN="-isystem .build/gen"
LINK=".build/gen/xdg-shell-protocol.c $(pkg-config --libs wayland-client)"
```

Why `-isystem` and not `-I`: it marks the generated Wayland header as a system
header, so `-Weverything` doesn't flood you with warnings about code you didn't
write. `LINK` is what a full program build needs on top of `src/rvlab.c`. If a link
fails with `undefined reference`, copy the missing `-l...` flags from the runner's
`*compilation*` buffer.

---

## 2. Install and smoke test

```sh
sudo dnf install clang compiler-rt llvm
sudo dnf install clang-tools-extra     # clang-tidy, clang-format (it also ships clangd; just don't use it)
sudo dnf install clang-analyzer        # scan-build, scan-view (check: package name)
sudo dnf install lld                   # optional: only for section 10.2 (RISC-V ELF linked by clang)
```

What each package is for:

| Package | Gives you | Used in |
|---|---|---|
| `clang` | the compiler, `clang --analyze` | 3, 4, 9, 10 |
| `compiler-rt` | sanitizer runtimes, libFuzzer, profile runtime (check: Fedora may already pull it in with `clang`) | 5, 6, 7, 8 |
| `llvm` | `llvm-mca`, `llvm-cov`, `llvm-profdata`, `llvm-objdump`, `opt` | 8, 9, 10, 11 |
| `clang-tools-extra` | `clang-tidy`, `clang-format` | 4, 12 |
| `clang-analyzer` | `scan-build` (HTML reports of analyzer paths) | 4 |

Smoke test: each line should end in `ok`.

```sh
printf 'int main(void){return 0;}\n' > .build/clang/t.c
clang -std=c89 -pedantic-errors .build/clang/t.c -o .build/clang/t && echo compile ok
clang -fsanitize=memory .build/clang/t.c -o .build/clang/t && .build/clang/t && echo msan ok
printf '#include <stddef.h>\nint LLVMFuzzerTestOneInput(const unsigned char *d, size_t n){(void)d;(void)n;return 0;}\n' > .build/clang/f.c
clang -fsanitize=fuzzer .build/clang/f.c -o .build/clang/f && .build/clang/f -runs=1000 2>/dev/null && echo fuzzer ok
echo 'addl %eax, %ebx' | llvm-mca > /dev/null && echo mca ok
clang-tidy --version > /dev/null && echo tidy ok
```

If `msan ok` or `fuzzer ok` fails with `cannot find ... libclang_rt...`, the
runtime package is missing: install `compiler-rt`.

---

## 3. A second compiler's warnings

Clang's front end is a separate implementation of C. It reads your code
differently, has warnings GCC lacks, and words its errors differently. Code that is
quiet on both compilers is more likely to be plain C89 and not "C that GCC accepts",
which helps the Windows port later.

### 3.1 Same strictness as the runner

```sh
clang -std=c89 -pedantic-errors -fsyntax-only -Wall -Wextra $GEN src/rvlab.c
```

`-fsyntax-only` parses and type-checks without generating code, so it's fast and
writes no files. If GCC accepts something and this rejects it (or the other way
round), one of the two found a real C89 conformance issue. Look it up before
deciding which one is right.

### 3.2 Discover everything clang can say: `-Weverything`

`-Weverything` turns on every warning clang has. It's too noisy for daily use but
a good way to find warnings you didn't know about. Count them by flag:

```sh
clang -std=c89 -pedantic-errors -fsyntax-only -Weverything $GEN src/rvlab.c 2>&1 \
  | grep -o '\[-W[^]]*\]' | sort | uniq -c | sort -rn
```

Then look at one kind in context, for example `-Wcomma`:

```sh
clang -std=c89 -pedantic-errors -fsyntax-only -Weverything $GEN src/rvlab.c 2>&1 \
  | grep -A3 'Wcomma\]' | less
```

Noise you can safely switch off with `-Wno-...`, and why:

| Warning | Why it's noise here |
|---|---|
| `-Wpadded` | Reports every hole the compiler adds inside a struct. Interesting once (it shows how layout and alignment work, COD ch. 2), but not a bug. |
| `-Wcovered-switch-default` | Complains about a `default:` in a switch that already covers every enum value. Your runner's rule (`-Wswitch-default`) says every switch has a default, so the two contradict each other. Keep your rule. |
| `-Wunsafe-buffer-usage` | Flags every pointer arithmetic expression. It's aimed at C++ codebases that can move to bounds-checked containers. C can't. |
| `-Wdeclaration-after-statement`, `-Wvla` | Already errors under `-std=c89 -pedantic-errors`. |

### 3.3 Everyday clang set

These are the ones that catch real bugs GCC doesn't warn about (or warns about
less precisely):

```sh
CLANGW="-Wall -Wextra -Wconversion -Wsign-conversion -Wshorten-64-to-32 \
 -Wconditional-uninitialized -Wcomma -Wmissing-variable-declarations \
 -Wreserved-identifier -Wimplicit-fallthrough -Wunreachable-code-aggressive \
 -Wassign-enum -Wloop-analysis -Wshadow-all -Wcast-qual -Wcast-function-type-strict \
 -Wformat=2 -Wstrict-prototypes -Wmissing-prototypes -Wdouble-promotion -Wundef \
 -Wbad-function-cast -Wnull-pointer-arithmetic -Wswitch-enum -Wswitch-default"
clang -std=c89 -pedantic-errors -fsyntax-only $CLANGW $GEN src/rvlab.c
```

| Warning | What it catches |
|---|---|
| `-Wshorten-64-to-32` | A 64-bit value (`size_t`, `long` on Linux) stored into 32 bits. Exactly the `long` trap from CLAUDE.md rule 4, seen from the other side. |
| `-Wconditional-uninitialized` | A variable that is set on some paths and read on all of them. GCC's `-Wmaybe-uninitialized` is similar but depends on the optimizer, so it comes and goes with `-O` levels. |
| `-Wcomma` | `a = b, c;` where you meant `;`. The comma operator is legal and almost never intended outside `for (...)`. |
| `-Wmissing-variable-declarations` | A global that isn't `static` and has no `extern` declaration in a header. In a unity build, that's usually a missing `static`. (GCC 14+ has it too, and the runner turns it on since 2026-12-20.) |
| `-Wreserved-identifier` | Names the C standard reserves: leading underscore plus capital (`_Foo`), double underscore, and so on. They can clash with compiler or system headers, MSVC's included. |
| `-Wassign-enum` | An integer outside an enum's values stored into an enum variable. |
| `-Wloop-analysis` | Loops whose condition variable never changes in the body, and similar mistakes. The main check, `-Wfor-loop-analysis`, is already in clang's `-Wall`. |
| `-Wunreachable-code-aggressive` | Code after a `return`, `break` or always-false condition. |
| `-Wcast-function-type-strict` | Casting a function pointer to a different function type. Calling through it is UB, and it matters for decode/dispatch tables. |

If clang answers one of these with `unknown warning option`, your clang version
doesn't have it: delete it from the list.

---

## 4. Clang static analyzer and clang-tidy

GCC's `-fanalyzer` (your `C-c m c`) and clang's analyzer follow paths through code
without running it, but they're different engines with different checkers. Each
finds bugs the other misses, so run both.

The unity build helps both: `src/rvlab.c` is one translation unit containing every
`.c` file, so the analyzer can follow calls from one file into another.

### 4.1 Quick run, text output

```sh
clang --analyze --analyzer-output text -std=c89 $GEN src/rvlab.c
```

With text output, clang writes no file (tested). Without `--analyzer-output text`
it would write a `.plist` file meant for IDEs.

Each finding is printed as numbered steps: "1. Assuming 'p' is null", "2. Taking
true branch", then the bug. Read the steps as the path the analyzer took. Every
"Assuming" is a condition it decided could go either way.

### 4.2 More checkers

List what's available, including experimental ("alpha") checkers:

```sh
clang -cc1 -analyzer-checker-help | less
clang -cc1 -analyzer-checker-help-alpha | less
```

Two worth turning on:

```sh
clang --analyze --analyzer-output text -std=c89 $GEN src/rvlab.c \
  -Xanalyzer -analyzer-checker=optin.performance.Padding \
  -Xanalyzer -analyzer-checker=optin.portability.UnixAPI
```

- `optin.performance.Padding` reports structs that would shrink if their fields were
  reordered. Like `-Wpadded` it isn't a bug finder, but it's a good lesson in
  alignment.
- `optin.portability.UnixAPI` reports `malloc(0)` and similar calls whose behaviour
  differs between C libraries, MSVC's included.

Alpha checkers are experimental and produce false positives. Try them, but don't
treat their findings as proof.

### 4.3 scan-build: the same findings as HTML with arrows

```sh
scan-build -o .build/clang/scan clang -std=c89 $GEN -c src/rvlab.c -o /dev/null
xdg-open .build/clang/scan/*/index.html
```

Each report shows your source with the path drawn on it, step by step. It's easier
to follow than text when a path jumps between functions. `scan-build` makes a new
dated folder per run. Delete old ones with `rm -r .build/clang/scan`.

### 4.4 clang-tidy

clang-tidy is a linter built on clang: hundreds of checks, grouped by prefix. A
useful starting set for C:

```sh
clang-tidy src/rvlab.c --header-filter='.*/src/.*' \
  --checks='-*,bugprone-*,cert-*,clang-analyzer-*,portability-*,misc-*,-bugprone-easily-swappable-parameters,-misc-include-cleaner' \
  -- -std=c89 $GEN
```

- Everything after `--` is the compile command, the same flags you'd give clang.
- `--header-filter` matters in a unity build. clang-tidy reports only the main file
  unless told otherwise, and to it the `.c` files that `rvlab.c` includes count as
  headers. Without the filter, you'd only see findings in `rvlab.c` itself.
- `cert-*` is the SEI CERT C coding standard. For example, `cert-err33-c` flags
  ignored return values from `fopen`, `fread` and `malloc`.
- `bugprone-easily-swappable-parameters` flags every function with two parameters of
  the same type. Too noisy for an emulator full of `u32` arguments.
- `misc-include-cleaner` expects one header per symbol, which doesn't fit a unity
  build.
- Never add `--fix` unless you want clang-tidy to edit your files.

List every check: `clang-tidy --list-checks --checks='*' | less`.

---

## 5. Fuzzing with libFuzzer

### 5.1 What it does

A fuzzer calls one function of yours with generated inputs, millions of times. Clang
instruments your code so libFuzzer sees which branches each input reached. Inputs
that reach new code are kept and mutated further. Combined with ASan and UBSan, a
bad input that makes your code read past a buffer or overflow a signed int becomes
a crash with a saved input file you can replay.

Tests check the inputs you thought of. A fuzzer finds the ones you didn't, and in
parsers that's where the bugs are.

Twin code worth fuzzing (from the guide's layout):

| Target | Input | What a fuzzer finds |
|---|---|---|
| ELF32 loader (`src/core/rv/`) | bytes of a file | header fields pointing past the end of the file, overlapping segments, size overflow in `offset + size` |
| HDL lexer and parser (`src/core/hdl/`) | source text | unterminated tokens, deep nesting, recovery after errors |
| Decoder / disassembler (R3) | 4 bytes | unhandled encodings, table index out of range |
| Assembler (`src/core/asm/`) | source text | same as the HDL parser |
| Anything that reads `tests/` vectors | file bytes | the same class as the ELF loader |

### 5.2 What your code needs to be fuzzable

A harness can only fuzz a function that:

1. **takes a buffer and a length** (`const u8 *buf, u32 len`), not a `FILE *` or a
   file name. This matches the guide's design anyway: files are read through
   `platform.h`, and the core parses bytes in memory.
2. **returns an error on bad input** instead of calling `exit()` or `abort()`. To the
   fuzzer, an exit or abort looks like a crash. Keep `assert` for "this can't happen"
   conditions only. A malformed file *can* happen.
3. **keeps no state between calls** and frees what it allocates. libFuzzer calls it
   millions of times in the same process, and LeakSanitizer reports leaks.

### 5.3 Where harnesses live

Suggested: a new top-level `fuzz/` folder, one harness per target
(`fuzz/fuzz_elf.c`, `fuzz/fuzz_hdl.c`). Notes:

- `fuzz/` isn't in CLAUDE.md's "Where the rules apply" table. If you create it, add a
  row. A good rule: harnesses follow the core rules (C89, `types.h`, no OS headers),
  so they'd also build with clang-cl on Windows.
- A harness has no `main()`: libFuzzer provides one. So it doesn't break "one
  `main()`, in `src/rvlab.c`", and the runner never treats it as a program
  (`C-c C-c` in `fuzz/` walks up and builds `rvlab`).
- `tests/` is for data only ("no C programs"), so harnesses don't go there. The
  crash inputs they find do (5.7).

### 5.4 A harness

Adapt the names to your loader once it exists:

```c
/* fuzz/fuzz_elf.c -- libFuzzer harness for the ELF32 loader.
   Built by hand with clang (clang-guide.md section 5). No main(): libFuzzer has one. */
#include <stddef.h>
#include "../src/core/types.h"
#include "../src/core/rv/elf.c"     /* unity build: include whatever .c files the loader needs */

static volatile int result;         /* keeps the optimizer from deleting the call */

int LLVMFuzzerTestOneInput(const unsigned char *data, size_t size);

int LLVMFuzzerTestOneInput(const unsigned char *data, size_t size)
{
    if (size > 1048576u)            /* skip inputs over 1 MiB: they only slow the fuzzer down */
        return 0;
    result = elf_load(data, (u32)size /* , your RAM buffer, etc. */);
    return 0;                       /* always 0; other values are reserved by libFuzzer */
}
```

Why `result` is `volatile`: if the harness ignores what the parser returns and the
parser has no other visible effect, `-O1` may delete the whole call. That happened
while testing the `flags.pdf` example: 100 million inputs in a minute and no bug
found. With the result stored, the same fuzzer found the bug in 0.05 seconds.

Why `const unsigned char *` and not `const uint8_t *` as in the LLVM docs:
libFuzzer finds this function by its name (C has no name mangling), and
`unsigned char` has the same representation as `uint8_t`. Writing it this way avoids
`<stdint.h>`, which is C99 (CLAUDE.md rule 1), and still matches `u8`.

### 5.5 Build, seed, run

```sh
clang -std=c89 -g -O1 -fsanitize=fuzzer,address,undefined -fno-sanitize-recover=all \
  fuzz/fuzz_elf.c -o .build/clang/fuzz_elf
```

- `-fsanitize=fuzzer` links libFuzzer and adds the coverage instrumentation.
- `address,undefined`: without sanitizers, a fuzzer finds only inputs that
  crash outright. With them, every out-of-bounds read and every signed overflow is a
  crash.
- `-fno-sanitize-recover=all`: by default UBSan prints and carries on, so libFuzzer
  wouldn't notice anything and wouldn't save the input. This makes UBSan abort.

Give it real inputs to start from (the *seed corpus*). It mutates those, which is
far faster than starting from nothing:

```sh
mkdir -p .build/fuzz/elf
cp .build/sw/hello.elf .build/fuzz/elf/
find third_party/riscv-tests/isa -name 'rv32ui-p-*' ! -name '*.dump' -exec cp {} .build/fuzz/elf/ \;
```

(The second line works once riscv-tests is built.)

Run it for five minutes:

```sh
./.build/clang/fuzz_elf .build/fuzz/elf -artifact_prefix=.build/fuzz/ -max_total_time=300
```

Reading the output:

```
#4096   NEW    cov: 212 ft: 498 corp: 31/18Kb exec/s: 2048 ...
```

- `NEW`: this input reached code no earlier input did; it's been added to the corpus.
- `cov`: code edges reached so far. If it stops growing for minutes, the fuzzer is
  stuck. A dictionary (5.6) or a better seed helps.
- `exec/s`: inputs per second. Thousands is normal. If it's low, the harness is
  doing too much per input.

When it finds a bug, it prints the sanitizer report and stops:
`Test unit written to .build/fuzz/crash-3f2a...`.

Useful options:

| Option | Effect |
|---|---|
| `-max_len=65536` | Largest input to try. By default it's chosen from the corpus. |
| `-jobs=4 -workers=4` | Four fuzzers in parallel, sharing the corpus. |
| `-dict=fuzz/hdl.dict` | Tokens to splice into inputs (5.6). |
| `-runs=0` | Run the corpus once and exit. Use it with coverage (8.3). |
| `-help=1` | All options. |

### 5.6 Text formats: give it a dictionary

For the HDL parser, random bytes rarely form the keyword `module`. A dictionary file
lists tokens the fuzzer should try. One quoted string per line:

```
"module"
"endmodule"
"assign"
"("
")"
";"
```

Put your HDL's real keywords in `fuzz/hdl.dict` (the ones above are placeholders)
and pass `-dict=fuzz/hdl.dict`. Seed the corpus with your own `hdl/` sources.

### 5.7 After a crash

```sh
./.build/clang/fuzz_elf .build/fuzz/crash-3f2a...                       # replay just that input
gdb --args ./.build/clang/fuzz_elf .build/fuzz/crash-3f2a...            # debug it
./.build/clang/fuzz_elf -minimize_crash=1 -runs=10000 .build/fuzz/crash-3f2a...   # shrink it
```

Once it's fixed, keep the (minimized) input as a regression test. Copy it to
`tests/`, for example `tests/elf/bad-phoff.bin`, and make `rvlab test` load it and
expect a clean error. Tests run from C, not from the fuzzer (CLAUDE.md layout rule
3).

That makes `tests/` hold binary files compared byte for byte. That's the point where
CLAUDE.md layout rule 5 says to add a `.gitattributes`, so a Windows checkout
doesn't add `\r` to them:

```
* text=auto eol=lf
*.bin binary
*.elf binary
```

To shrink a corpus that's grown large while keeping its coverage:
`./.build/clang/fuzz_elf -merge=1 .build/fuzz/elf-min .build/fuzz/elf`.

### 5.8 Beyond "does it crash": round trips and differential fuzzing

A harness can `assert` any property, and a failed assert is a crash the fuzzer
saves. Two such properties fit Twin well:

- **Disassembler ↔ assembler round trip.** Take 4 input bytes as an instruction word.
  If your decoder says it's valid, disassemble it to text, assemble the text back,
  and `assert` you get the same word. That's two tools checking each other on every
  encoding the fuzzer can reach.
- **Golden model vs. C cycle model (or gate CPU).** Treat the input as a short
  program, run N steps in both engines, and `assert` their retire records match.
  It's the guide's lockstep idea (design rule 2) with generated programs instead
  of hand-written ones.

`assert` only works without `-DNDEBUG`, which is the case in the build line above.

---

## 6. MemorySanitizer

MSan reports reads of uninitialized memory: a variable or `malloc` block used before
anything was written to it. Valgrind (`C-c m v`) finds the same class of bug.
MSan is compiled in, so it runs at roughly 3× slowdown instead of Valgrind's
roughly 20–50×. That matters once `rvlab` is a GUI running a CPU simulation.

```sh
clang -std=c89 -g -O1 -fno-omit-frame-pointer \
  -fsanitize=memory -fsanitize-memory-track-origins=2 \
  $GEN src/rvlab.c $LINK -o .build/clang/rvlab.msan
./.build/clang/rvlab.msan test
```

- `track-origins=2` adds a second stack trace: where the uninitialized memory came
  from (which `malloc`, which local variable), not just where it was read. It makes
  the program slower but the reports much more useful.
- MSan can't be combined with ASan. It's its own build, like TSan in the runner.
- **Caveat: everything has to be instrumented.** MSan knows about the C library, but
  not about other shared libraries such as `libwayland-client`. Memory those
  libraries write looks uninitialized to MSan, so you get false reports. Run MSan on
  code paths that don't touch the window, like `rvlab test`, and leave the GUI
  path to Valgrind.

Reading a report: `WARNING: MemorySanitizer: use-of-uninitialized-value` followed by
a stack (where it was *used*, typically a branch on the value), then
`Uninitialized value was created by ...` (where it came from).

---

## 7. Sanitizers GCC doesn't have

### 7.1 `implicit-conversion`: values that silently changed

```sh
clang -std=c89 -g -O0 -fno-omit-frame-pointer \
  -fsanitize=address,undefined,implicit-conversion -fno-sanitize-recover=all \
  $GEN src/rvlab.c $LINK -o .build/clang/rvlab.conv
./.build/clang/rvlab.conv test
```

`-Wconversion` warns at compile time that a conversion *might* lose information.
This reports at run time when one *did*: "implicit conversion from type 'int' of
value 300 changed the value to 44 (8-bit, unsigned)", with the file and line.

It only checks implicit conversions. An explicit cast like `(u8)x` is never
reported, because a cast says you meant it. So it rewards the habit
`-Wconversion` is teaching you: write the cast where truncation is intended, and
let everything else be checked.

This isn't UB. C defines what these conversions do, so it's not part of `undefined`.
It's a "you probably didn't mean this" check.

### 7.2 `unsigned-integer-overflow`: use carefully

Unsigned wraparound is defined in C, and an emulator depends on it: RISC-V `ADD`
*is* 32-bit wraparound. Turned on for the whole program, this sanitizer would fire
on every correct `ADD`. It's useful for code where wraparound is always a bug, such
as size calculations (`count * sizeof(T)`) in allocators or loaders.

To exclude the CPU core without `__attribute__((no_sanitize))` (banned in core
code, CLAUDE.md rule 7), use an ignore-list file:

```sh
printf 'src:*/core/rv/*\n' > .build/clang/ignore.txt
clang ... -fsanitize=unsigned-integer-overflow -fsanitize-ignorelist=.build/clang/ignore.txt ...
```

### 7.3 `function`: calls through the wrong function-pointer type

Clang's `-fsanitize=undefined` includes `function` on x86-64 (tested on clang 23),
and GCC's doesn't have it. It catches calling a function through a pointer
of a different type, which is UB and easy to do in a dispatch table. You get it
automatically with `-fsanitize=undefined` in any clang build above.

---

## 8. Source-based coverage (llvm-cov)

The runner's `C-c m C` uses gcov with `-fcondition-coverage`
(`gcov -b -c --conditions`), which already counts lines, which way each branch went,
and which conditions of each `&&`/`||` were never shown to matter (MC/DC). What
clang's coverage adds:

- counts mapped to exact source *regions*, such as each side of `a && b` or `?:`,
  shown under the line they belong to;
- MC/DC test vectors (8.2): which pairs of runs prove each condition, so the
  missing test is easier to see than in gcov's "condition 1 not covered";
- coverage of clang builds, such as a fuzzer (8.3). gcov can't read those.

### 8.1 Build, run, report

```sh
clang -std=c89 -g -O0 -fprofile-instr-generate -fcoverage-mapping \
  $GEN src/rvlab.c $LINK -o .build/clang/rvlab.cov
LLVM_PROFILE_FILE=.build/clang/rvlab.profraw ./.build/clang/rvlab.cov test
llvm-profdata merge -sparse .build/clang/rvlab.profraw -o .build/clang/rvlab.profdata
llvm-cov report .build/clang/rvlab.cov -instr-profile=.build/clang/rvlab.profdata
```

`report` prints a table per file: regions, functions, lines and branches covered.

### 8.2 Read it per line

```sh
llvm-cov show .build/clang/rvlab.cov -instr-profile=.build/clang/rvlab.profdata \
  -show-branches=count -show-line-counts-or-regions src/core/rv/decode.c | less -R
```

Or as HTML: `-format=html -output-dir=.build/clang/cov`, then
`xdg-open .build/clang/cov/index.html`.

A good question for this report: *did `rvlab test` run every `case` of the decoder's
opcode switch?* A `case` with count 0 is an instruction your tests never ran.

MC/DC coverage (every condition shown to affect the outcome on its own, as used for
avionics software): add `-fcoverage-mcdc` to the build and `-show-mcdc` to
`llvm-cov show` (tested on clang 23).

### 8.3 What did the fuzzer reach?

Build the harness with coverage too, run the corpus once, and look:

```sh
clang -std=c89 -g -O1 -fsanitize=fuzzer -fprofile-instr-generate -fcoverage-mapping \
  fuzz/fuzz_elf.c -o .build/clang/fuzz_elf.cov
LLVM_PROFILE_FILE=.build/clang/fuzz.profraw ./.build/clang/fuzz_elf.cov .build/fuzz/elf -runs=0
llvm-profdata merge -sparse .build/clang/fuzz.profraw -o .build/clang/fuzz.profdata
llvm-cov show .build/clang/fuzz_elf.cov -instr-profile=.build/clang/fuzz.profdata | less -R
```

Code with count 0 is code the fuzzer never reached. Add a seed or dictionary entry
that gets there.

---

## 9. Seeing what the compiler did

### 9.1 The AST: see C's implicit conversions

Clang can print the syntax tree it built from your code, with every conversion C
inserts written out. For learning C89's integer promotions, nothing is clearer.
Make a small file, for example `.build/clang/promo.c`:

```c
unsigned char a = 200, b = 100;
int main(void) { unsigned char c = a + b; return c; }
```

```sh
clang -std=c89 -fsyntax-only -Xclang -ast-dump -Xclang -ast-dump-filter -Xclang main \
  .build/clang/promo.c | less -R
```

You'll see `ImplicitCastExpr <IntegralCast> 'int'` around `a` and `b`: both are
promoted to `int` before the addition (K&R A6.1 and A6.5). The sum is 300, and
another `ImplicitCastExpr` narrows it back to `unsigned char`, which gives 44. That
last cast is exactly what `-Wconversion` warns about and 7.1 catches at run time.

### 9.2 LLVM IR: SSA form

```sh
clang -std=c89 -O1 -S -emit-llvm -fno-discard-value-names -o - file.c | less
```

LLVM IR is the compiler's internal language between C and assembly. It's in SSA
form: every value is assigned exactly once, and `phi` instructions pick a value
depending on which block control came from. It's worth seeing next to your own HDL
IR and its passes (`src/core/hdl/`: constant folding and so on), because LLVM's
passes do the same kind of thing on software. `-fno-discard-value-names` keeps your
variable names, which Fedora's clang would otherwise replace with `%0`, `%1`, ...

To watch one pass build SSA from the naive version:

```sh
clang -std=c89 -O0 -Xclang -disable-O0-optnone -S -emit-llvm -fno-discard-value-names -o .build/clang/f.ll file.c
opt -passes=mem2reg -S .build/clang/f.ll | less
```

The first file stores every variable on the stack (`alloca`, `load`, `store`). After
`mem2reg` they're registers and `phi` nodes.

### 9.3 Same function, two compilers

```sh
gcc   -std=c89 -O2 -S -masm=intel -fno-asynchronous-unwind-tables -o .build/clang/f.gcc.s   file.c
clang -std=c89 -O2 -S -masm=intel -fno-asynchronous-unwind-tables -o .build/clang/f.clang.s file.c
diff -y -W 180 .build/clang/f.gcc.s .build/clang/f.clang.s | less
```

Or in Emacs, `M-x ediff-files` (built in, no config needed). Use a small file with
one function: the whole of `rvlab.c` would be thousands of lines. When the two
compilers make very different choices (unrolling, vectorizing, branch vs.
conditional move), it's worth finding out why.

### 9.4 Why didn't that loop vectorize?

```sh
clang -std=c89 -O2 -c -o /dev/null \
  -Rpass=loop-vectorize -Rpass-missed=loop-vectorize -Rpass-analysis=loop-vectorize file.c
```

The `-R` options print *remarks*, the optimizer explaining itself: "vectorized loop
(width 4)", or "loop not vectorized: could not determine number of loop
iterations". GCC's equivalent is `-fopt-info-vec-all` (your `C-c m a` shows the GCC
side).

---

## 10. RISC-V with clang

Clang is a cross-compiler out of the box: one binary targets every architecture LLVM
supports. You don't need a separate RISC-V clang.

### 10.1 Compare the RISC-V code from both compilers

The flags mirror `sw/.dir-locals.el`:

```sh
RV="-march=rv32im_zicsr -mabi=ilp32 -mcmodel=medany -ffreestanding -nostdlib -fno-pic -O2"
riscv64-linux-gnu-gcc $RV -S -o .build/clang/hello.gcc.s sw/hello.c
clang --target=riscv32-unknown-elf $RV -S -o .build/clang/hello.clang.s sw/hello.c
diff -y -W 160 .build/clang/hello.gcc.s .build/clang/hello.clang.s | less
```

### 10.2 A clang-built ELF for your emulator (needs `lld`)

```sh
clang --target=riscv32-unknown-elf $RV -nostartfiles -static -fuse-ld=lld \
  -T sw/board.ld sw/crt0.S sw/hello.c -o .build/clang/hello.clang.elf      # (check)
```

(check: lld handles most GNU linker scripts, and clang's built-in assembler reads
most GNU assembly, but `board.ld` and `crt0.S` may need small changes.)

Why bother: once the golden model runs `hello.elf`, run the clang build too.
Different compilers choose different instructions. If a program works when built
with GCC and fails when built with clang, either your emulator gets an
instruction wrong that GCC happens never to use, or the program has UB. Both are
worth knowing.

### 10.3 A second reference disassembler for R3

The guide has you check your disassembler against
`riscv64-linux-gnu-objdump -d -M no-aliases`. LLVM's is an independent
implementation:

```sh
llvm-objdump -d -M no-aliases .build/sw/hello.elf
```

When the two references disagree on an encoding, look it up in the spec. That's
exactly the kind of corner case your own disassembler needs to get right.

---

## 11. llvm-mca: cycles, throughput, ports

`llvm-mca` takes a block of assembly and simulates it on LLVM's model of a CPU,
using the same scheduling data the compiler uses to order instructions. It shows how
many cycles one iteration takes, which execution ports each instruction uses, where
the bottleneck is, and a timeline of every instruction through the pipeline. GCC has
no equivalent. It's the most direct way to see mechanical sympathy (and COD ch. 4's
pipeline ideas) on a real core.

### 11.1 x86: analyze a loop

1. Write the loop in a small file and compile it to assembly. Leave out
   `-masm=intel`: llvm-mca reads AT&T syntax by default.

   ```sh
   clang -std=c89 -O2 -S -fno-asynchronous-unwind-tables -o .build/clang/loop.s loop.c
   ```

2. Open `.build/clang/loop.s` and find the loop: a label such as `.LBB0_3:` and the
   jump back to it (`jne .LBB0_3`). Put marker comments around it:

   ```
   # LLVM-MCA-BEGIN sum
   .LBB0_3:
           addl    (%rdi,%rcx,4), %eax
           incq    %rcx
           cmpq    %rcx, %rsi
           jne     .LBB0_3
   # LLVM-MCA-END
   ```

   The markers go in the `.s` file, never in your C. Putting them in C would need
   inline `asm`, which CLAUDE.md rule 7 bans from the core.

3. Run it:

   ```sh
   llvm-mca -iterations=100 -timeline -bottleneck-analysis .build/clang/loop.s | less
   ```

Reading the output:

| Section | Meaning |
|---|---|
| `Total Cycles`, `IPC` | Cycles for all iterations, and instructions per cycle. |
| `Block RThroughput` | Cycles per iteration if the loop runs forever. The number to compare between versions of a loop. |
| `Resource pressure per iteration` | How busy each execution port is. One port near 1.0 while the others idle is your bottleneck. |
| `Timeline view` | One row per instruction: `D` dispatched, `e` executing, `E` done, `R` retired, `=` waiting for an input. Long `=` runs are dependency chains. |

By default llvm-mca models the CPU you're running on. To model another, use
`-mcpu=znver4`, `-mcpu=alderlake`, and so on. `llvm-mca -mcpu=help < /dev/null` lists them.

### 11.2 RISC-V: a real core's model next to yours

LLVM has scheduling models for real RISC-V cores, such as SiFive's in-order,
dual-issue 7-series:

```sh
clang --target=riscv32-unknown-elf -march=rv32im_zicsr -mabi=ilp32 -O2 -S -o .build/clang/rvloop.s loop.c
# add the LLVM-MCA-BEGIN / LLVM-MCA-END markers as above, then:
llvm-mca -mtriple=riscv32 -mcpu=sifive-e76 -timeline .build/clang/rvloop.s | less
```

When your C cycle model (`src/core/model/`) gives a CPI for the same loop, this is a
sanity check from a model of real silicon.

### 11.3 Limits

llvm-mca is a static model. It assumes every load hits the L1 cache and every branch
is predicted correctly, and it repeats the block as if nothing else were running.
Real measurements come from `perf stat` (`C-c m p`). Use llvm-mca to understand
*why* a loop has the speed it has, and perf to measure what it actually is.

---

## 12. clang-format (read-only use)

clang-format rewrites code into a consistent layout. It only edits a file if you
pass `-i`. Without it, you just see what it would do:

```sh
clang-format --style='{BasedOnStyle: LLVM, IndentWidth: 4, BreakBeforeBraces: Linux}' file.c \
  | diff -u file.c - | less
```

`BreakBeforeBraces: Linux` puts a function's `{` on its own line and keeps
`if`/`for` braces on the same line, like `sw/hello.c`. If you ever like the result,
those options can go in a `.clang-format` file in the repo root. It isn't a bug
finder: skip it if you prefer your own layout.

---

## 13. Deliberately left out

| Tool | Why not |
|---|---|
| clangd | Your choice: navigation stays on `etags-regen-mode` (`~/.emacs` section 8). |
| `-Wthread-safety` | Needs `__attribute__` annotations on locks and data, which CLAUDE.md rule 7 bans in core code. `C-c m T` (TSan) and `C-c m h` (Helgrind) cover races. |
| `__attribute__((no_sanitize))`, inline `asm` markers | Rule 7. Ignore lists (7.2) and markers in the `.s` file (11.1) do the same job. |
| CFI, SafeStack | Hardening against attackers that needs LTO and gives little to a learning project. |
| Clang in the Emacs runner | Your decision: one compiler in the editor. |

---

## 14. Quick reference

| I want to... | Command (section) |
|---|---|
| hear what clang thinks of my C | `clang -std=c89 -pedantic-errors -fsyntax-only $CLANGW $GEN src/rvlab.c` (3.3) |
| find warnings I don't know | `-Weverything` piped to the counter (3.2) |
| run clang's analyzer | `clang --analyze --analyzer-output text ...` (4.1) |
| see analyzer paths as HTML | `scan-build -o .build/clang/scan clang ...` (4.3) |
| lint for CERT C rules | `clang-tidy ... --checks='-*,cert-*,bugprone-*'` (4.4) |
| fuzz a parser | harness (5.4), build (5.5), run with seed corpus |
| uninitialized reads, fast | `-fsanitize=memory` on `rvlab test` (6) |
| catch silent truncation at run time | `-fsanitize=implicit-conversion` (7.1) |
| branch and region coverage | `-fprofile-instr-generate -fcoverage-mapping` + `llvm-cov` (8) |
| see integer promotions | `-Xclang -ast-dump` (9.1) |
| see SSA / LLVM IR | `-S -emit-llvm` (9.2) |
| compare GCC and clang code | `-S` both, `diff -y` or `ediff-files` (9.3, 10.1) |
| ask why a loop didn't vectorize | `-Rpass-missed=loop-vectorize` (9.4) |
| cycles and ports of a loop | `llvm-mca -timeline -bottleneck-analysis` (11) |
