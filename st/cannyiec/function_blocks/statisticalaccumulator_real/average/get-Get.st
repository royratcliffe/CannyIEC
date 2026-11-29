(* --- Interface --- *)
VAR
END_VAR

(* --- Implementation --- *)
IF n = 0 THEN
  Average := NaN;
  RETURN;
END_IF;

Average := mean;
