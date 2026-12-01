(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n < 1 THEN
	RMS := NaN;
	RETURN;
END_IF;

RMS := SQRT(m2 / UDINT_TO_LREAL(n) + mean * mean);
