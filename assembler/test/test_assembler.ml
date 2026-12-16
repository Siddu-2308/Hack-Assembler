open Assembler

let assemble s = Parser.parse_string s |> Machine.assemble

let check source expected =
  let actual = assemble source in
  if actual <> expected then
    failwith (Printf.sprintf "unexpected encoding for %S: %s" source
      (String.concat " " (List.map Machine.to_bits actual)))

let reject line source =
  match assemble source with
  | exception Ast.Error (n, _) when n = line -> ()
  | _ -> failwith ("expected error in " ^ source)

let () =
  check "// Add\r\n @2\nD = A\n@3\nD=D+A // sum\n@0\nM=D"
    [2; 0xec10; 3; 0xe090; 0; 0xe308];
  check "\n // empty\n" [];
  check "@0\n@32767" [0; 32767];
  check "@end\n0;JMP\n(start)\n@i\n@j\n@i\n(end)\n@start\n@end"
    [5; 0xea87; 16; 17; 16; 2; 5];
  check "@i\n@I\n@_a.b$c:1" [16; 17; 18];
  check "@SP\n@LCL\n@ARG\n@THIS\n@THAT\n@SCREEN\n@KBD"
    [0; 1; 2; 3; 4; 16384; 24576];
  for i = 0 to 15 do check ("@R" ^ string_of_int i) [i] done;
  let comps = [
    "0",42; "1",63; "-1",58; "D",12; "A",48; "M",112;
    "!D",13; "!A",49; "!M",113; "-D",15; "-A",51; "-M",115;
    "D+1",31; "A+1",55; "M+1",119; "D-1",14; "A-1",50; "M-1",114;
    "D+A",2; "D+M",66; "D-A",19; "D-M",83; "A-D",7; "M-D",71;
    "D&A",0; "D&M",64; "D|A",21; "D|M",85
  ] in
  (* Try each computation with all eight destination and jump choices.
     The empty strings exercise instructions that omit either field. *)
  List.iter (fun (comp, bits) ->
    List.iteri (fun d dest ->
      List.iteri (fun j jump ->
        check (dest ^ comp ^ jump) [57344 + bits*64 + d*8 + j]
      ) [""; ";JGT"; ";JEQ"; ";JGE"; ";JLT"; ";JNE"; ";JLE"; ";JMP"]
    ) [""; "M="; "D="; "MD="; "A="; "AM="; "AD="; "AMD="]
  ) comps;
  List.iter (reject 1)
    ["@"; "@-1"; "@32768"; "@1a"; "@a-b"; "(1)"; "()"; "(x"; "(SP)";
     "D="; "=D"; "D;;JMP"; "D;"; "D;BAD"; "D=A=M"; "AA=D"; "D=A+M"; "/"];
  reject 3 "(loop)\n@0\n(loop)";
  reject 4 "// hi\n\n@1\nD=2";
  let full = String.concat "\n" (List.init 32768 (fun _ -> "@0")) in
  reject 32769 (full ^ "\n@0");
  assert (Machine.to_bits 2 = "0000000000000010");
  assert (Machine.to_bits 0xea87 = "1110101010000111");
  assert (Machine.to_bytes 0xea87 = "\xea\x87")
