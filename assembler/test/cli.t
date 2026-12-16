Read stdin, resolve a forward reference, and ignore comments.

  $ printf '@end\n0;JMP // skip\n(end)\n@0\n' | ../bin/main.exe
  0000000000000010
  1110101010000111
  0000000000000000

Read a file and compare raw output byte for byte.

  $ printf '@2\nD=A\n' > Add.asm
  $ ../bin/main.exe --bytes Add.asm > actual.bin
  $ printf '\000\002\354\020' > expected.bin
  $ cmp expected.bin actual.bin

Report the source line and leave stdout empty on failure.

  $ printf '@0\n// invalid address follows\n@32768\n' > Bad.asm
  $ ../bin/main.exe Bad.asm > output.hack
  Bad.asm:3: address outside 0..32767
  [1]
  $ test ! -s output.hack
