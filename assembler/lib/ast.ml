module Reg = struct
   type destination = A | D | M | AD | AMD | DM  | AM |NULL
   type regc= M | D | A 
   type aorm= A | M
end

module Jump = struct
   type jinst = NULL |JGT | JEQ | JGE | JLT | JNE | JLE | JMP

end

module Comp = struct
 type const=Zero|One|MinusOne
 type unaryop=BNeg|UMinus|Succ|Pred|ID 
 type binaryop=Add|Sub|BAnd|BOr
 type output =
    | Const of const
    | Uapply of unaryop * Reg.regc
    | Bapply of binaryop * Reg.aorm
end

type cinst = {
  destination : Reg.destination option;
  output      : Cinst.output;
  jump        : Jump.jinst option;
}

type 'v instruction =
  | A of 'v
  | C of cinst
  | L of string
let map f = function
  | A x -> A (f x)
  | C _ as c -> c
  | L x -> L x