(* --- Interface --- *)
FUNCTION_BLOCK RegisteredInterfaces
VAR_INPUT
END_VAR
VAR_OUTPUT
END_VAR
VAR
	heap : ConsHeap;
	head : CONS_REG := CONS_NIL;
	itfs : ARRAY[1..CONS_MAX] OF __SYSTEM.IQueryInterface;
END_VAR
