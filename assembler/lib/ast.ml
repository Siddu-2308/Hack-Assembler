module Reg=struct
	type t=A
	       |D
		|M

end
module Inst =struct
	type jinst=JMP

	type cinst ={ destination :Reg.t list;
			out       :unit;
			jump      :jinst option 
		    }	

	type 'v t= A of 'v
		   | C of cinst

	let map f =function
		|A x -> A(f x)
		|C ci -> C ci	
end

module Prog =struct 

	type 'v t=( 'v Inst.t) list

	let map f ilist =List.map (Inst.map f) ilist
end
