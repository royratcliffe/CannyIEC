(* --- Interface --- *)
METHOD find : BOOL
VAR_INPUT
	head : CONS_REG;
	tail : CONS_REG;
END_VAR
VAR
	found : BOOL;
END_VAR

(* --- Implementation --- *)
found := head = tail;

IF NOT found THEN
	found := findp(head, tail) <> CONS_NIL;
END_IF

find := found;
