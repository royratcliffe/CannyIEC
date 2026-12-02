(* --- Interface --- *)
METHOD remove : BOOL
VAR_IN_OUT
	head : CONS_REG;
END_VAR
VAR_INPUT
	tail : CONS_REG;
END_VAR
VAR
END_VAR

(* --- Implementation --- *)
IF tail = CONS_NIL THEN
	remove := FALSE;
	RETURN;
END_IF

IF findp(head, tail) THEN
	head := cdr(tail);
	rplacd(tail, CONS_NIL);
	remove := TRUE;
ELSE
	remove := FALSE;
END_IF
