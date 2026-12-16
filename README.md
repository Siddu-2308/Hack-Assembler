<p align="center">
  <img src="docs/hack-banner.svg" alt="Hack Assembler — OCaml toolchain" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Language-OCaml-EC6813?style=flat-square&logo=ocaml&logoColor=white" alt="OCaml">
  <img src="https://img.shields.io/badge/Build-Dune-7855A6?style=flat-square" alt="Dune">
  <img src="https://img.shields.io/badge/Target-Hack%2016--bit-553C9A?style=flat-square" alt="Hack 16-bit">
</p>

<p align="center">
  A nand2tetris Hack assembler written in OCaml. Converts Hack assembly into 16-bit machine code with symbol resolution and clear error messages.
</p>

## ✨ Features

- Parse A-instructions, C-instructions and labels.
- Resolve forward labels and allocate variables from RAM address 16.
- Support predefined symbols such as `SP`, `R0`, `SCREEN` and `KBD`.
- Emit binary text or raw bytes in big-endian order.
- Report errors with source line numbers.

## 🚀 Quick start

Requirements are OCaml 4.13+ and Dune 3.16+.

```bash
cd assembler
dune build
dune runtest
printf '@2\nD=A\n' | dune exec assembler
```

Expected output

```text
0000000000000010
1110110000010000
```

## 📦 Assemble a file

Run these commands from the `assembler` directory.

```bash
# Write one 16-bit binary word per line
dune exec assembler -- Add.asm > Add.hack

# Write two raw bytes per instruction, high byte first
dune exec assembler -- --bytes Add.asm > Add.bin
```

Omit the filename to read from standard input. Errors are written to stderr with a nonzero exit status.

## ⚙️ How it works

```mermaid
flowchart LR
    A["Hack source"] --> B["Parse instructions"]
    B --> C["Resolve symbols"]
    C --> D["Encode words"]
    D --> E["Text or raw bytes"]
```

The first pass records label addresses. The second resolves symbols and assigns new variables in first-use order. The encoder then packs instruction fields into 16-bit words.

## 🗂️ Project structure

```text
assembler/
├── bin/main.ml            # CLI and file handling
├── lib/
│   ├── ast.ml             # Instructions and symbol resolution
│   ├── parser.ml          # Syntax validation and parsing
│   └── machine.ml         # Encoding and output
├── test/
│   ├── test_assembler.ml   # Encoding and validation tests
│   └── cli.t               # CLI tests
├── dune-project
└── assembler.opam
```

## 🧪 Testing

```bash
cd assembler
dune runtest
```

Tests cover instruction encodings, symbols, invalid input, output formats and CLI behavior.

## 📚 Background

Built for the [nand2tetris](https://www.nand2tetris.org/) Hack platform. A-instruction literals range from 0 to 32767. Use canonical mnemonics such as `MD=D+M`.
