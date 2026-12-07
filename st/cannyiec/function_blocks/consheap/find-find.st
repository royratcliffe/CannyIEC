(* --- Interface --- *)
(* Checks whether tail is present in the cons list starting at head.
   Returns TRUE when head and tail are the same register, or when tail
   can be found by traversing the list; otherwise returns FALSE. *)
METHOD find : BOOL
VAR_INPUT
	head : CONS_REG; (* Register at which to start searching. *)
	tail : CONS_REG; (* Register to search for. *)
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
