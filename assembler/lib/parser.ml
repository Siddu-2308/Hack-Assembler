(** * The parsing result. *)
module Result = struct
  type 'a t   = Okey of 'a * string
              | Err

  let map f = function
    | Okey (x,str) -> Okey (f x, str)
    | Err          -> Err

end

(** * The parser type. *)
type 'a t = string -> 'a Result.t

let map f p = fun input -> Result.map f (p input)


(** Run the parser as a token scanner *)
let rec scan (p : 'a t) input = if String.length input == 0 then Result.Okey ([], "")
                                else match p input with
                                     | Result.Okey (x, rest) -> Result.map (List.cons x) (scan p rest)
                                     | Result.Err            -> Result.Err


(* break : string -> (char, string) option *)
let break input = let n = String.length input in
                  if n == 0 then None
                  else let x = input.[0] in
                       let xs = String.sub input 1 (n - 1) in
                       Some (x , xs)


(* char t = string -> char Result.t *)
let satisfy (pred : char -> bool)  : char t =
  fun (inp : string) ->
        match break inp with
        | Some (x, xs) -> if pred x then Result.Okey (x, xs) else Result.Err
        | None -> Result.Err

let char c = satisfy ((==) c)

let return x = fun inp -> Result.Okey (x, inp )

let comma = char ','
let semi  = char ';'

let seq (p1 : 'a t) (p2 : 'b t) : 'b t = fun input ->
  match p1 input with
  | Result.Okey ( _ , rest) -> p2 rest
  | Result.Err             -> Result.Err


let qes (p1 : 'a t) (p2 : 'b t) : 'a t = fun input ->
  match p1 input with
  | Result.Okey ( x1 , rest) -> Result.map (fun _ -> x1) (p2 rest)
  | Err             -> Err



module Chr = struct

  let inInterval a b x = Char.compare a x <= 0 && Char.compare x b <= 0
  let digit = inInterval '0' '9'
  let alpha c = inInterval 'a' 'z' c || inInterval 'A' 'Z' c
  let hexdigit c = digit c || inInterval 'a' 'f' c || inInterval 'A' 'F' c

end

let digitP = satisfy Chr.digit
let hexdigitP = satisfy Chr.hexdigit

let implode xs = String.of_seq (List.to_seq xs)

let rec string str = match break str with
  | Some (x , xs)  -> seq (seq (char x) (string xs)) (return str)
  | None           -> return ""


                             (* many : 'a t -> ('a list) t *)

let rec many p = fun input ->
  match p input with
  | Result.Okey (x, rest) -> Result.map (List.cons x) (many p rest)
  | Err                   -> Result.Okey ([], input)


let int = let to_int xs = int_of_string (implode xs) in
          map to_int (many digitP)

let hexint = many hexdigitP

let skip p = seq p (return ())

let skipSpaces = skip (many (skip (char ' ')))

let lexeme p = qes p skipSpaces

let trry p  = fun input ->
  match p input with
  | Result.Okey (x, rest) -> Result.Okey (Some x, rest)
  | Err                   -> Result.Okey (None, input)

(* parens : 'a t -> 'a t  *)
let parens p = seq ( char '(' ) (qes p (char ')' ))
