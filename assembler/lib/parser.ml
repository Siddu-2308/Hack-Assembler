open Ast

(* The first bit selects A (0) or RAM[A] (1) as the second ALU input.
   The remaining six bits tell the ALU which operation to perform. *)
let computations = [
  "0", 0b0101010; "1", 0b0111111; "-1", 0b0111010;
  "D", 0b0001100; "A", 0b0110000; "M", 0b1110000;
  "!D", 0b0001101; "!A", 0b0110001; "!M", 0b1110001;
  "-D", 0b0001111; "-A", 0b0110011; "-M", 0b1110011;
  "D+1", 0b0011111; "A+1", 0b0110111; "M+1", 0b1110111;
  "D-1", 0b0001110; "A-1", 0b0110010; "M-1", 0b1110010;
  "D+A", 0b0000010; "D+M", 0b1000010;
  "D-A", 0b0010011; "D-M", 0b1010011;
  "A-D", 0b0000111; "M-D", 0b1000111;
  "D&A", 0b0000000; "D&M", 0b1000000;
  "D|A", 0b0010101; "D|M", 0b1010101
]

(* Each destination gets one bit. For example, MD writes the result
   to both M (001) and D (010), giving 011. *)
let destinations = ["M",1; "D",2; "MD",3; "A",4; "AM",5; "AD",6; "AMD",7]
let jumps = ["JGT",1; "JEQ",2; "JGE",3; "JLT",4; "JNE",5; "JLE",6; "JMP",7]

let lookup line kind table key =
  match List.assoc_opt key table with
  | Some bits -> bits
  | None -> error line "invalid %s %S" kind key

let digit = function '0'..'9' -> true | _ -> false
let initial = function
  | 'a'..'z' | 'A'..'Z' | '_' | '.' | '$' | ':' -> true
  | _ -> false

let symbol line s =
  if s = "" || not (initial s.[0]) ||
     not (String.for_all (fun c -> initial c || digit c) s)
  then error line "invalid symbol %S" s;
  s

let parse_address line s =
  if s <> "" && String.for_all digit s then
    match int_of_string_opt s with
    | Some n when n >= 0 && n <= 32767 -> Literal n
    | _ -> error line "address outside 0..32767"
  else Symbol (symbol line s)

(* For D=M;JGT, split off JGT first, then separate D from M.
   An omitted field gets zero bits. An explicit separator needs a value. *)
let parse_c line s =
  let body, jump = match String.split_on_char ';' s with
    | [body] -> body, 0
    | [body; j] -> body, lookup line "jump" jumps j
    | _ -> error line "multiple jump separators"
  in
  let destination, comp = match String.split_on_char '=' body with
    | [comp] -> 0, comp
    | [d; comp] -> lookup line "destination" destinations d, comp
    | _ -> error line "multiple destination separators"
  in
  C { destination; output = lookup line "computation" computations comp; jump }

let clean s =
  let buf = Buffer.create 32 in
  let rec loop i =
    if i < String.length s then
      match s.[i] with
      | '/' when i + 1 < String.length s && s.[i+1] = '/' -> ()
      | ' ' | '\t' | '\r' -> loop (i+1)
      | c -> Buffer.add_char buf c; loop (i+1)
  in
  loop 0;
  Buffer.contents buf

let parse_line line raw =
  let s = clean raw in
  let n = String.length s in
  if n = 0 then None else
  let instruction = match s.[0] with
    | '@' -> A (parse_address line (String.sub s 1 (n-1)))
    | '(' when s.[n-1] = ')' -> L (symbol line (String.sub s 1 (n-2)))
    | _ -> parse_c line s
  in
  Some (line, instruction)

let parse_string s =
  String.split_on_char '\n' s
  |> List.mapi (fun i -> parse_line (i+1))
  |> List.filter_map Fun.id

(* Count blank lines and comments too, so errors point to the same
   line numbers the reader sees in their editor. *)
let parse_channel ic =
  let rec read line acc =
    match input_line ic with
    | raw ->
        let acc = match parse_line line raw with
          | None -> acc
          | Some instruction -> instruction :: acc
        in
        read (line+1) acc
    | exception End_of_file -> List.rev acc
  in
  read 1 []
