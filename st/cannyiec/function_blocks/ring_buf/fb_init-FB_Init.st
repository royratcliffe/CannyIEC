(* --- Interface --- *)
METHOD FB_Init : BOOL
VAR_INPUT
	bInitRetains : BOOL;
	bInCopyCode  : BOOL;
	udiCapacity  : UDINT;
END_VAR

(* --- Implementation --- *)
capacity := udiCapacity;
