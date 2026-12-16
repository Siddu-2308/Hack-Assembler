# Hack assembler in OCaml

Assemble nand2tetris Hack assembly into 16-bit machine words. Run these
commands from the `assembler` directory with OCaml 4.13+ and Dune 3.16+.

```sh
dune build
dune runtest
printf '@2\nD=A\n' | dune exec assembler
```

Expected output

```text
0000000000000010
1110110000010000
```

## Assemble a file

```sh
dune exec assembler -- Add.asm > Add.hack
dune exec assembler -- --bytes Add.asm > Add.bin
```

Omit the filename to read standard input until EOF. Text output has one
16-digit binary word per line. Raw output uses two bytes per instruction,
high byte first, without separators. Errors go to stderr with a nonzero
exit status. Assembly finishes before any words are printed.

## Implementation

- `lib/parser.ml` removes whitespace and `//` comments, validates symbols
  and translates standard Hack mnemonics into instruction fields.
- `lib/ast.ml` assigns ROM addresses to labels, then resolves references
  and allocates variables in first-use order from RAM[16] through RAM[16383].
  Symbols are case-sensitive. Predefined names and labels cannot be redefined.
- `lib/machine.ml` packs the fields into words and formats the output.
- `bin/main.ml` handles arguments, files and error reporting.

Use canonical spellings such as `MD=D+M`. A-instruction literals are
decimal integers from 0 through 32767. Programs may contain up to 32768
instructions, excluding labels and comments.
