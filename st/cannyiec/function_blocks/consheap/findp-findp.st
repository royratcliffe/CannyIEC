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
(* Finds the element in the list that precedes the specified "find"
   target element. Returns CONS_NIL if not found or if it is the first
   element. The head could be CONS_NIL if the list is empty.

   Winds through the list until it reaches the given element or the end
   of the list. Returns the element preceding the found element if
   found, otherwise CONS_NIL. *)
findp := CONS_NIL;

WHILE tail <> CONS_NIL DO
	IF find = tail THEN
		EXIT;
	END_IF

	findp := tail;
	tail  := cdr(tail);
END_WHILE

IF tail = CONS_NIL THEN
	findp := CONS_NIL;
END_IF
