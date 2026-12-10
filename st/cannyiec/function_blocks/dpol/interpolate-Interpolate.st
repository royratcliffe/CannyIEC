(* --- Interface --- *)
(*
============================================================================
Method : Interpolate

Purpose:
    Appends a sample point to the interpolation data and updates the
    interpolating polynomial when the next array position is in range.

Operation:
    J is the next sample position, derived from N. The candidate abscissa and
    ordinate are stored in X and Y, then DPLINT rebuilds the coefficients.
    Success advances N and marks the polynomial valid. Failure recalculates
    the polynomial for the last successful sample count.
============================================================================
*)
METHOD Interpolate : BOOL
VAR_INPUT
	(* Candidate abscissa appended to the sample data *)
	Abscissa : LREAL;
	(* Ordinate corresponding to the candidate abscissa *)
	Ordinate : LREAL;
END_VAR
VAR
	(* Array index of the candidate sample *)
	J            : DINT := N + 1;
	(* TRUE only when DPLINT accepts the candidate sample *)
	Interpolated : BOOL := FALSE;
END_VAR

(* --- Implementation --- *)
(* Store the candidate and rebuild its divided-difference coefficients. *)
IF (J >= 1) AND (J <= POLDIM) THEN
	X[J]         := Abscissa;
	Y[J]         := Ordinate;
	Interpolated := DPLINT(J, X, Y, C);

	IF Interpolated THEN
		(* Include the candidate in the supported sample count. *)
		N := J;
		Pol := TRUE;
	ELSE
		(* Restore the coefficients for the last successful sample count. *)
		Pol := DPLINT(N, X, Y, C);
	END_IF
END_IF;

(* Report whether the candidate was accepted and added to the polynomial. *)
Interpolate := Interpolated;
