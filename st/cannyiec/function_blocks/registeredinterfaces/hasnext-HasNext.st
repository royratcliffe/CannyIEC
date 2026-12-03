(* --- Interface --- *)
METHOD HasNext : BOOL
VAR_IN_OUT
	opaque : USINT;
END_VAR
VAR_OUTPUT
	itf   : __SYSTEM.IQueryInterface;
	flags : BYTE;
END_VAR
VAR
	tail : CONS_REG;
	has  : BOOL;
END_VAR

(* --- Implementation --- *)
IF opaque = 0 THEN
	tail := head;
ELSE
	tail := heap.cdr(opaque);
END_IF

has := tail <> CONS_NIL;

IF has THEN
	itf   := itfs[tail AND CONS_MAX];
	flags := heap.car(tail);
ELSE
	itf   := 0;
	flags := 0;
END_IF

opaque  := tail;
HasNext := has;
