(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n = 0 THEN
  Min := NaN;
  RETURN;
END_IF;

Min := lo;
