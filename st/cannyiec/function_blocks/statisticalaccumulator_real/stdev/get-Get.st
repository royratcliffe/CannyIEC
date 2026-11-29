(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n < 2 THEN
  StDev := NaN;
  RETURN;
END_IF;

StDev := SQRT(m2 / (TO_REAL(n) - TO_REAL(1)));
