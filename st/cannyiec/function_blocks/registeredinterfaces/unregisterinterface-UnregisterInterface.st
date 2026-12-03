(* --- Interface --- *)
METHOD UnregisterInterface : BOOL
VAR_INPUT
	itf   : __SYSTEM.IQueryInterface;
	flags : BYTE := 0;
END_VAR
VAR
	opaque   : USINT := 0;
	itfHas   : __SYSTEM.IQueryInterface;
	flagsHas : BYTE;
END_VAR

(* --- Implementation --- *)
UnregisterInterface := FALSE;

WHILE HasNext(opaque, itf => itfHas, flags => flagsHas) DO
	IF itfHas = itf AND flagsHas = flags THEN
		itfs[opaque]        := 0;
		UnregisterInterface := heap.remove(head, opaque);
		EXIT;
	END_IF
END_WHILE
