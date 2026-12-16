type address = Literal of int | Symbol of string

(* Each C-instruction field stores its validated Hack bit pattern. *)
type cinst = { destination : int; output : int; jump : int }
(* Before resolution, @loop holds a symbol and @42 holds a literal.
   After resolution, both A-instructions hold an integer address. *)
type 'a instruction = A of 'a | C of cinst | L of string

exception Error of int * string
let error line fmt = Printf.ksprintf (fun message -> raise (Error (line, message))) fmt

let predefined () =
  let table = Hashtbl.create 64 in
  (* SP through THAT are aliases for R0 through R4, in that order. *)
  List.iteri (fun i name -> Hashtbl.add table name i)
    ["SP"; "LCL"; "ARG"; "THIS"; "THAT"];
  for i = 0 to 15 do
    Hashtbl.add table ("R" ^ string_of_int i) i
  done;
  Hashtbl.add table "SCREEN" 16384;
  Hashtbl.add table "KBD" 24576;
  table

let resolve program =
  let symbols = predefined () in
  (* Labels name the next ROM word and consume no space themselves. *)
  let rom = ref 0 in
  List.iter (fun (line, instruction) ->
    if !rom >= 32768 then error line "ROM address exceeds 32767";
    match instruction with
    | L name ->
        if Hashtbl.mem symbols name then error line "symbol %S already defined" name;
        Hashtbl.add symbols name !rom
    | A _ | C _ -> incr rom
  ) program;
  (* Now that we know every label, even a forward reference like @END
     can be distinguished from a new variable. Variables start after R15. *)
  let next = ref 16 in
  let address line name =
    match Hashtbl.find_opt symbols name with
    | Some value -> value
    | None ->
        (* RAM[16384] is the first word of screen memory. *)
        if !next >= 16384 then error line "variable RAM exhausted";
        let value = !next in
        Hashtbl.add symbols name value;
        incr next;
        value
  in
  List.filter_map (function
    | _, L _ -> None
    | _, C fields -> Some (C fields)
    | _, A (Literal n) -> Some (A n)
    | line, A (Symbol name) -> Some (A (address line name))
  ) program
