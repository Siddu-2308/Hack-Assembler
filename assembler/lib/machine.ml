module Constant = struct
	let constantf (c: Ast.Cinst.const) :int list =
		match c with 
		|Zero-> [0;1;0;1;0;1;0]
        |One-> [0;1;1;1;1;1;1]
        |MinusOne-> [0;1;1;1;0;1;0]

    module Unary = struct
        let defaultregc(r : Ast.Reg.regc) : int list=
            match r with
            |D -> [0;0;0;1;1]
            |A -> [0;1;1;0;0]
            |M -> [1;1;1;0;0]
        let defaultunary (o : Ast.Cinst.unaryop) : int list =
            match o with 
            |ID -> [0;0]
            |BNeg -> [0;1]
            |UMinus -> [1;1]
            |Pred -> [1;0]
            |Succ -> [1;1]
        let succ (r : Ast.Reg.regc) : int list =
            match r with
            |D -> [0;0;1;1;1;1;1]
            |A -> [0;1;1;0;1;1;1]
            |M -> [1;1;1;0;1;1;1]
        let encode (o: Ast.Cinst.unaryop)(r : Ast.Reg.regc) : int list =
            match o with
            |Succ -> succ r
            |_ -> (defaultunary o) @ (defaultregc r)
    end
        
    module Binary = struct
        let encode (o: Ast.Cinst.binaryop) (r: Ast.Reg.aorm) : int list =
            let ambit =
                match r with 
                |A-> 0
                |M -> 1 
            in
            let opbits =
                match o with
                |Add -> [0;0;0;0;1;0]
                | Sub -> [0;1;0;0;1;1]
                            | SubFrom -> [0;0;0;1;1;1]
                            | BAnd -> [0;0;0;0;0;0]
                            | BOr -> [0;1;0;1;0;1]
            in
            ambit :: opbits
    end

    let encode (out :Ast.Cinst.output) :int list =
            match out with
            | Ast.Cinst.Const c -> constantf r
            | Ast.Cinst.Uapply o r -> unary.encode o r
            | Ast.Cinst.Bapply o r -> binary.encode o r
end
