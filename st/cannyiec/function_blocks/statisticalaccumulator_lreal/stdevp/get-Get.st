(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n < 1 THEN
  StDevP := NaN;
  RETURN;
END_IF;

StDevP := SQRT(m2 / UDINT_TO_LREAL(n));
