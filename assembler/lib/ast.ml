module Reg = struct
   type destination = A | D | M | AD | AMD | DM | ADM
   let reg =function
   | M ->[0;0;1]
   | D ->[0;1;0]
   | A ->[1;0;0]
   | AD ->[1;0;1]
   | AMD ->[1;1;1]
   | DM ->[1;1;0]
   | ADM ->[1;1;1]

   type regc= M | D | A
   type aorm= A | M
end

module Jump = struct
   type jump = JGT | JEQ | JGE | JLT | JNE | JLE | JMP
   let jump =function
   | JGT ->[0;0;1]
   | JEQ ->[0;1;0]
   | JGE ->[0;1;1]
   | JLT ->[1;0;0]
   | JNE ->[1;0;1]
   | JLE ->[1;1;0]
   | JMP ->[1;1;1]

end

module Cinst = struct
 type const=Zero|One|MinusOne
 type unaryop=BNeg|UMinus|Succ|Pred|ID 
 type binaryop=Add|Sub|BAnd|BOr
 type output =
    | Const of const
    | Uapply of unaryop * Reg.regc
    | Bapply of binaryop * Reg.aorm
end

type cinst = {
  destination : Reg.destination;
  output      : Cinst.output;
  jump        : Jump.jinst;
}

type inst =
  | A of int
  | C of cinst

type 'v instruction =
  | A of 'v
  | C of cinst

let map f = function
  | A x -> A (f x)
  | C _ as c -> c
