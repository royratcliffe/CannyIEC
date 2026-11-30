(* --- Interface --- *)
(***********************************************************************
 *                                       StatisticalAccumulator_REAL.Rev
 ***********************************************************************
 *
 **     Synopsis
 *
 *      Rev(x : REAL)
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
 *      TRUE if x is within REPSILONEQ's tolerance of the current
 *      minimum or maximum, indicating that the extrema may need to be
 *      recalculated.  FALSE if the accumulator is empty or neither
 *      extremum is within that tolerance.
 *
 **********************************************************************)
METHOD PUBLIC Rev : BOOL
VAR_INPUT
	x       : REAL;
	epsilon : REAL := REAL#1E-6;
END_VAR
VAR
	oldMean : REAL;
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
		mean    := mean - (x - mean) / UDINT_TO_REAL(n);
		m2      := m2 - (x - oldMean) * (x - mean);
		IF m2 < 0.0 THEN
			m2 := 0.0;
		END_IF;
	END_IF;

	(* TRUE signals that x may have invalidated an extremum and the caller should recalculate. *)
	Rev := REPSILONEQ(x, lo, epsilon) OR REPSILONEQ(x, hi, epsilon);
ELSE
	Rev := FALSE;
END_IF;
