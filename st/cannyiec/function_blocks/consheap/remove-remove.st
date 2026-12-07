(* --- Interface --- *)
METHOD remove : BOOL
VAR_IN_OUT
	head : CONS_REG;
END_VAR
VAR_INPUT
	tail : CONS_REG;
END_VAR
VAR
	prev : CONS_REG;
END_VAR

(* --- Implementation --- *)
remove := FALSE;

IF tail = CONS_NIL THEN
	RETURN;
END_IF

IF head = tail THEN
	head := cdr(tail);
	rplacd(tail, CONS_NIL);
	remove := TRUE;
ELSE
	prev := findp(head, tail);

	IF prev <> CONS_NIL THEN
		rplacd(prev, cdr(tail));
		rplacd(tail, CONS_NIL);
		remove := TRUE;
	END_IF
END_IF
