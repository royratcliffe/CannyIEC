(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n < 1 THEN
  Variance := NaN;
  RETURN;
END_IF;

Variance := m2 / UDINT_TO_LREAL(n);
