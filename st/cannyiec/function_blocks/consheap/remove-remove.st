(* --- Interface --- *)
METHOD remove : BOOL
VAR_IN_OUT
	head : CONS_REG;
END_VAR
VAR_INPUT
	tail : CONS_REG;
END_VAR
VAR
	find : CONS_REG;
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
	find := findp(head, tail);

	IF find <> CONS_NIL THEN
		rplacd(find, cdr(tail));
		rplacd(tail, CONS_NIL);
		remove := TRUE;
	END_IF
END_IF
