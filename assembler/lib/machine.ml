type minst = int

(* An A-instruction already fits in 15 bits, leaving the top bit clear.
   A C-instruction has the layout 111 ccccccc ddd jjj. The prefix
   0xe000 sets the three leading bits, leaving room for the fields. *)
let encode = function
  | Ast.A n -> n
  | Ast.C { destination; output; jump } ->
      0xe000 lor (output lsl 6) lor (destination lsl 3) lor jump
  | Ast.L _ -> invalid_arg "unresolved label"

let assemble program = Ast.resolve program |> List.map encode

let to_bits (word : minst) =
  String.init 16 (fun i -> if word land (1 lsl (15-i)) = 0 then '0' else '1')

(* Write the high byte first, regardless of the host machine’s byte order. *)
let to_bytes (word : minst) =
  String.init 2 (function 0 -> Char.chr (word lsr 8) | _ -> Char.chr (word land 255))

let pp_strings oc words =
  List.iter (fun word -> output_string oc (to_bits word); output_char oc '\n') words

let pp_bytes oc words =
  List.iter (fun word -> output_string oc (to_bytes word)) words
