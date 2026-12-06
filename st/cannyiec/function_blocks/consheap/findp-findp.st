(* --- Interface --- *)
METHOD findp : CONS_REG
VAR_INPUT
	head : CONS_REG;
	find : CONS_REG;
END_VAR
VAR
	tail : CONS_REG := head;
END_VAR

(* --- Implementation --- *)
(* Finds the element in the list that precedes the specified tail
   element. Returns CONS_NIL if the tail element is not found or if it
   is the first element. The head could be CONS_NIL if the list is
   empty.

   Winds through the list until it reaches the given tail or
   the end of the list. Returns the element preceding the tail if found,
   otherwise CONS_NIL. *)
findp := CONS_NIL;

WHILE tail <> CONS_NIL DO
	IF head = tail THEN
		EXIT;
	END_IF

	findp := tail;
	tail  := cdr(tail);
END_WHILE
