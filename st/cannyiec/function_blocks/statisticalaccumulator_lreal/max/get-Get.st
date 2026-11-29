(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n = 0 THEN
  Max := NaN;
  RETURN;
END_IF;

Max := hi;
