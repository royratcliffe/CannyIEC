(* --- Interface --- *)
METHOD Interpolate : BOOL
VAR_INPUT
	(* Abscissa at which the interpolating polynomial is evaluated *)
	Abscissa : LREAL;
	(* Polynomial value at abscissa *)
	Ordinate : LREAL;
END_VAR
VAR
	J            : DINT := N + 1;
	Interpolated : BOOL := FALSE;
END_VAR

(* --- Implementation --- *)
IF (J >= 1) AND (J <= POLDIM) THEN
	X[J]         := Abscissa;
	Y[J]         := Ordinate;
	Interpolated := POLINT;

	IF Interpolated THEN
		N := J;
	END_IF
END_IF;

Interpolate := Interpolated;
