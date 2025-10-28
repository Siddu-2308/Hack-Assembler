module Constant = struct
	let constantf (c: Ast.Cinst.const) :int list =
		match c with 
		|Zero-> [0;1;0;1;0;1;0]
        |One-> [0;1;1;1;1;1;1]
        |MinusOne-> [0;1;1;1;0;1;0]