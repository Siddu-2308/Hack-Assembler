open Assembler

let () =
  let bytes = ref false and file = ref None in
  let input path =
    match !file with
    | None -> file := Some path
    | Some _ -> raise (Arg.Bad "expected one input file")
  in
  Arg.parse ["--bytes", Arg.Set bytes, " Emit two bytes per word, high byte first"]
    input "Usage: assembler [--bytes] [file.asm]";
  let source = Option.value !file ~default:"<stdin>" in
  try
    let program = match !file with
      | None -> Parser.parse_channel stdin
      | Some path ->
          let ic = open_in path in
          Fun.protect ~finally:(fun () -> close_in_noerr ic)
            (fun () -> Parser.parse_channel ic)
    in
    (* Resolve the whole program before printing so a late error cannot
       leave a partially assembled program on stdout. *)
    let words = Machine.assemble program in
    if !bytes then (
      set_binary_mode_out stdout true;
      Machine.pp_bytes stdout words
    ) else Machine.pp_strings stdout words;
    flush stdout
  with
  | Ast.Error (line, message) ->
      Printf.eprintf "%s:%d: %s\n" source line message;
      exit 1
  | Sys_error message -> prerr_endline message; exit 1
