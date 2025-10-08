# An assembler for HACK using OCaml

An assembler for nand2tetris's HACK assembly language using OCaml. I'll refer to the HACK assembly language using HACK ASM throughout this file.


## File info

- `lib/ast.ml` contains types related to the abstract syntax of HACK ASM and functions to operate on the same - to resolve labels, to make a symbol table and to finally translate the abstract HACK ASM syntax to the machine language type `minst`, found inside `lib/machine.ml`

- `lib/machine.ml` contains types related to the output machine language, along with functions to operate on those types - like translating the abstract machine instructions (`minst` values) to 16-character strings consisting of 0's and 1's, or to two bytes. Some functions have been provided towards the end to print the final output in one of these two possible formats.

- `lib/parser.ml` contains code to parse the input string or file, remove comments and unnecessary spaces, etc., before validating each instruction (and raising an exception if it's invalid) and then converting it to it's corresponding abstract syntax. The output of this is to be processed using the functions in `lib/ast.ml`, which will further be processed by the functions in `lib/machine.ml` to generate the final assembled output.

- `bin/main.ml` is the main file, containing the top-level code for the assembler. It takes string input from `stdin` till it encounters EOF (end of file), and prints the assembled output to `stdout` as a bunch of 16-character strings in different lines, by default. Uncommenting the last two lines of the file and commenting the line before that lets you use the `pp_bytes` function instead of the `pp_strings` function, which will instead print the assembled output as two bytes per instruction, rather than a 16-character string per input. This is more accurate, as it writes to the memory exactly what the processor should read, instead of "faking" it by printing a string for an instruction. But, the default option is to print the strings, for readability, and for comparison against nand2tetris's online assembler.
