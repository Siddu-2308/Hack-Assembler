

module Reg = struct
  type t = A | D | M
end



(* Destination combinations for C-instructions *)
module Dest = struct
  type t =
    | Null
    | M
    | D
    | MD
    | A
    | AM
    | AD
    | AMD

  (* Convert destination to register list *)
  let to_reg_list = function
    | Null -> []
    | M -> [Reg.M]
    | D -> [Reg.D]
    | MD -> [Reg.M; Reg.D]
    | A -> [Reg.A]
    | AM -> [Reg.A; Reg.M]
    | AD -> [Reg.A; Reg.D]
    | AMD -> [Reg.A; Reg.M; Reg.D]

end



module Jump = struct
  type t =
    | Null   (* No jump *)
    | JGT    (* Jump if > 0 *)
    | JEQ    (* Jump if = 0 *)
    | JGE    (* Jump if >= 0 *)
    | JLT    (* Jump if < 0 *)
    | JNE    (* Jump if != 0 *)
    | JLE    (* Jump if <= 0 *)
    | JMP    (* Unconditional jump *)
end


module Inst = struct
  (* C-instruction structure *)
  type cinst = {
    destination : Dest.t;
    computation : Comp.t;
    jump        : Jump.t;
  }

  (* Instruction parameterized by address/symbol type *)
  type 'v t =
    | A of 'v    (* A-instruction: @value *)
    | C of cinst (* C-instruction: dest=comp;jump *)

  (* Map function to transform address/symbol values *)
  let map f = function
    | A x -> A (f x)
    | C ci -> C ci
end

(* Program structure *)
module Prog = struct
  type 'v t = ('v Inst.t) list

  (* Map function over all instructions in program *)
  let map f prog = List.map (Inst.map f) prog

end

(* Helper functions for common instruction patterns *)
module Helpers = struct
  let a_inst value = Inst.A value

  let c_inst ?(dest=Dest.Null) ?(jump=Jump.Null) comp =
    Inst.C { destination = dest; computation = comp; jump = jump }

  let load_constant_to_d value =
    [ a_inst value; c_inst ~dest:Dest.D Comp.A ]

  let store_d_to_memory addr =
    [ a_inst addr; c_inst ~dest:Dest.M Comp.D ]

  let unconditional_jump addr =
    [ a_inst addr; c_inst ~jump:Jump.JMP Comp.Zero ]
end
