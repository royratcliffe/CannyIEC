(* --- Interface --- *)
{attribute 'analysis' := '-40'}
(***********************************************************************
 *                                      StatisticalAccumulator_LREAL.Acc
 ***********************************************************************
 *
 **     Synopsis
 *
 *      Acc(x : LREAL)
 *
 **     Description
 *
 *      The Acc method adds a value to the accumulator.
 *
 *      The accumulator saturates when the sample counter reaches the
 *      maximum UDINT value of 4 294 967 295: further samples are
 *      ignored rather than allowed to wrap the counter back to zero
 *      and corrupt the statistics.
 *
 **********************************************************************)
METHOD PUBLIC Acc
VAR_INPUT
  x : LREAL;
END_VAR
VAR
  delta  : LREAL;
  delta2 : LREAL;
END_VAR

(* --- Implementation --- *)
(* Saturate rather than overflow the sample counter. *)
IF n = 16#FFFF_FFFF THEN
  RETURN;
END_IF;

(* Update the counter, the running mean, the running sum of squared
   differences from the mean (Welford's online algorithm), and the
   minimum and maximum values. *)
n := n + 1;
delta := x - mean;
mean := mean + delta / UDINT_TO_LREAL(n);
delta2 := x - mean;
m2 := m2 + delta * delta2;
IF n = 1 THEN
  lo := x;
  hi := x;
ELSE
  IF x < lo THEN
    lo := x;
  END_IF;
  IF x > hi THEN
    hi := x;
  END_IF;
END_IF;
