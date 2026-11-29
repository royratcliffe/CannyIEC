(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n = 0 THEN
  Maximum := NaN;
  RETURN;
END_IF;

Maximum := hi;
