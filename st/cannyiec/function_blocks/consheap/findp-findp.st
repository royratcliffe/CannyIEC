(* --- Interface --- *)
METHOD findp : BOOL
VAR_IN_OUT
	head : CONS_REG;
END_VAR
VAR_INPUT
	tail : CONS_REG;
END_VAR

(* --- Implementation --- *)
(* Finds the element in the list that precedes the specified tail
   element. Returns CONS_NIL if the tail element is not found or if it
   is the first element. The head could be CONS_NIL if the list is
   empty.

   Winds the head through the list until it reaches the given tail or
   the end of the list. Returns the element preceding the tail if found,
   otherwise CONS_NIL. *)
WHILE head <> tail DO
	IF head = CONS_NIL THEN
		EXIT;
	END_IF

	head := cdr(head);
END_WHILE

findp := head <> CONS_NIL;
