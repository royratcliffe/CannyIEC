(* --- Interface --- *)
METHOD UnregisterInterface : BOOL
VAR_INPUT
	itf : __SYSTEM.IQueryInterface;
END_VAR
VAR
	opaque : USINT := 0;
	itfHas : __SYSTEM.IQueryInterface;
END_VAR

(* --- Implementation --- *)
UnregisterInterface := FALSE;

WHILE HasNext(opaque, itf => itfHas) DO
	IF itfHas = itf THEN
		itfs[opaque]        := 0;
		UnregisterInterface := heap.remove(head, opaque);
		EXIT;
	END_IF
END_WHILE
