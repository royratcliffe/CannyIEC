(* --- Interface --- *)
(***********************************************************************
 *                                      StatisticalAccumulator_LREAL.Rev
 ***********************************************************************
 *
 **     Synopsis
 *
 *      Rev(x : LREAL, epsilon : LREAL) : BOOL
 *
 **     Description
 *
 *      The Rev method reverses a value out of the accumulator.  This
 *      assumes that the given value has previously been added to the
 *      accumulator with the Acc method.
 *
 *      This method does not update the minimum and maximum.
 *
 **     Return Value
 *
 *      TRUE if x is within LREPSILONEQ's tolerance of the current
 *      minimum or maximum, indicating that the extrema may need to be
 *      recalculated.  FALSE if the accumulator is empty or neither
 *      extremum is within that tolerance.
 *
 **********************************************************************)
METHOD PUBLIC Rev : BOOL
VAR_INPUT
	x       : LREAL;
	epsilon : LREAL := LREAL#1E-12;
END_VAR
VAR
	oldMean : LREAL;
END_VAR

(* --- Implementation --- *)
IF n > 0 THEN
	n := n - 1;
	IF n = 0 THEN
		mean := 0.0;
		m2   := 0.0;
	ELSE
		(* Reverse of Welford's update: unwind the running mean, then
		   remove the value's contribution to the sum of squared
		   differences.  Clamp at zero against rounding drift. *)
		oldMean := mean;
		mean    := mean - (x - mean) / UDINT_TO_LREAL(n);
		m2      := m2 - (x - oldMean) * (x - mean);
		IF m2 < 0.0 THEN
			m2 := 0.0;
		END_IF;
	END_IF;

	(* TRUE signals that x may have invalidated an extremum and the caller should recalculate. *)
	Rev := LREPSILONEQ(x, lo, epsilon) OR LREPSILONEQ(x, hi, epsilon);
ELSE
	Rev := FALSE;
END_IF;
