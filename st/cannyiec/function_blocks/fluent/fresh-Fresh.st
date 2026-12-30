(* --- Interface --- *)
METHOD Fresh
VAR_INPUT
	xHolds : BOOL;
END_VAR

(* --- Implementation --- *)
IF xHolds THEN
	eTrivalent := Trivalent.holding;
ELSE
	eTrivalent := Trivalent.notHolding;
END_IF

tKnownAt := SysTimeRtcHighRes;
