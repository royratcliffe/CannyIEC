(* --- Interface --- *)
(*
============================================================================
Method : Interpolate

Purpose:
    Adds a point to the interpolation data and updates the interpolating
    polynomial when there is room for the new data point.

Operation:
    The next available position is derived from N. The point is stored in X
    and Y, then DPLINT updates the polynomial coefficients. If interpolation
    succeeds, N advances to include the new point. If it fails, the last
    successful polynomial is recalculated.
============================================================================
*)
METHOD Interpolate : BOOL
VAR_INPUT
	(* Abscissa at which the new polynomial point is added *)
	Abscissa : LREAL;
	(* Polynomial ordinate at the supplied abscissa *)
	Ordinate : LREAL;
END_VAR
VAR
	(* Array index for the next interpolation point *)
	J            : DINT := N + 1;
	(* TRUE when the new point updates the polynomial successfully *)
	Interpolated : BOOL := FALSE;
END_VAR

(* --- Implementation --- *)
(* Store and interpolate the point only while J is a supported array index. *)
IF (J >= 1) AND (J <= POLDIM) THEN
	X[J]         := Abscissa;
	Y[J]         := Ordinate;
	Interpolated := DPLINT(J, X, Y, C);

	IF Interpolated THEN
		(* Record the new point in the supported data range. *)
		N := J;
		Pol := TRUE;
	ELSE
		(* Preserve the polynomial for the last successful data range. *)
		Pol := DPLINT(N, X, Y, C);
	END_IF
END_IF;

(* Report whether the polynomial was successfully interpolated with the new point. *)
Interpolate := Interpolated;
