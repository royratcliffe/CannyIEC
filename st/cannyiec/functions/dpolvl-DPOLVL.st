(* --- Interface --- *)
{attribute 'analysis' := '-81, -180'}
FUNCTION DPOLVL : BOOL
VAR_INPUT
	(* Query abscissa at which the interpolating polynomial is evaluated *)
	XX : LREAL;
	(* Number of interpolation samples; valid range is 1 through POLDIM *)
	N : DINT;
	(* Original sample abscissae used to calculate C *)
	X : ARRAY[1..POLDIM] OF LREAL;
	(* Newton divided-difference coefficients from POLINTD *)
	C : ARRAY[1..POLDIM] OF LREAL;
END_VAR
VAR_OUTPUT
	(* Evaluated polynomial value; zero when N is outside the supported range *)
	YY : LREAL;
END_VAR
VAR
	(* Index of the coefficient and corresponding Newton factor *)
	K : DINT;
	(* Accumulated product of factors (XX - X[j]) and current polynomial value *)
	Pione, Pone : LREAL;
	(* Product and value temporaries for one Newton-form evaluation step *)
	Pitwo, Ptwo : LREAL;
END_VAR

(* --- Implementation --- *)
(* Define the output even when N is outside the supported range. *)
YY := LREAL#0.0;
IF (N >= 1) AND (N <= POLDIM) THEN
	(* Nested multiplication evaluates the Newton-form polynomial. *)
	Pione := LREAL#1.0;
	Pone  := C[1];
	IF N = 1 THEN
		YY := Pone;
	ELSE
		FOR K := 2 TO N DO
			(* Extend the Newton basis by (XX - X[K - 1]) and add its term. *)
			Pitwo := (XX - X[K - 1]) * Pione;
			Pione := Pitwo;
			Ptwo  := Pone + Pitwo * C[K];
			Pone  := Ptwo;
		END_FOR;

		YY := Ptwo;
	END_IF;

	DPOLVL := TRUE;
ELSE
	DPOLVL := FALSE;
END_IF;
