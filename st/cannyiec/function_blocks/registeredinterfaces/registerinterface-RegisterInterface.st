(* --- Interface --- *)
METHOD RegisterInterface : BOOL
VAR_INPUT
	itf   : __SYSTEM.IQueryInterface;
	flags : BYTE := 0;
END_VAR
VAR
	unregistered : BOOL;
	tail         : CONS_REG;
END_VAR

(* --- Implementation --- *)
unregistered := UnregisterInterface(itf, flags);

(* Sanity check for input interface. Fail to register if NULL. *)
IF itf = 0 THEN
	RegisterInterface := FALSE;
	RETURN;
END_IF

tail := heap.collect();

(* Fail to register if no space in the heap. *)
IF tail = CONS_NIL THEN
	RegisterInterface := FALSE;
	RETURN;
END_IF

(* Register the interface. Add it to the back of the registered
   interfaces list. *)
itfs[tail AND CONS_MAX] := itf;
heap.rplaca(tail, flags);
heap.append(head, tail);
RegisterInterface := TRUE;
