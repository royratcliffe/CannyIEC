(* --- Interface --- *)
FUNCTION LREPSILONEQ : BOOL
VAR_INPUT
	lrLHS     : LREAL;               (* nominal left-hand side *)
	lrRHS     : LREAL;               (* nominal right-hand side *)
	lrEpsilon : LREAL := REAL#1E-12; (* allowable difference *)
END_VAR

(* --- Implementation --- *)
LREPSILONEQ := ABS(lrLHS - lrRHS) <= lrEpsilon;
