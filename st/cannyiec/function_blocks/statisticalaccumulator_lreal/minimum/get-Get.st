(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n = 0 THEN
  Minimum := NaN;
  RETURN;
END_IF;

Minimum := lo;
