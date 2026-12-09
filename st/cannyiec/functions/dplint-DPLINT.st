(* --- Interface --- *)
{attribute 'analysis' := '-41, -81, -180'}
FUNCTION DPLINT : BOOL
VAR_INPUT
	(* Number of interpolation samples; valid range is 1 through POLDIM *)
	N : DINT;
	(* Sample abscissae, indexed from 1 through POLDIM *)
	X : ARRAY[1..POLDIM] OF LREAL;
	(* Sample ordinates corresponding to X *)
	Y : ARRAY[1..POLDIM] OF LREAL;
END_VAR
VAR_IN_OUT
	(* Newton divided-difference coefficients, indexed from 1 through POLDIM *)
	C : ARRAY[1..POLDIM] OF LREAL;
END_VAR
VAR
	(* Outer coefficient index and inner divided-difference index *)
	K, I : DINT;
	(* Index used to initialise the complete output array *)
	J : DINT;
	(* Difference between the current and preceding sample abscissae *)
	Dif : LREAL;
END_VAR

(* --- Implementation --- *)
(* Start with a defined failure status and clear unused coefficient entries. *)
DPLINT := FALSE;
FOR J := 1 TO POLDIM DO
	C[J] := LREAL#0.0;
END_FOR;

(* Reject empty input and counts exceeding the fixed POLDIM array capacity. *)
IF (N >= 1) AND (N <= POLDIM) THEN
	DPLINT := TRUE;
	(* The first Newton coefficient is the first sample ordinate. *)
	C[1] := Y[1];
	IF N >= 2 THEN
		FOR K := 2 TO N DO
			(* Refine Y[K] into its divided difference against prior samples. *)
			C[K] := Y[K];
			FOR I := 1 TO K - 1 DO
				Dif := X[I] - X[K];
				(* Equal abscissae make the divided difference undefined. *)
				IF Dif = LREAL#0.0 OR LREPSILONEQ(Dif, LREAL#0.0) THEN
					DPLINT := FALSE;
					RETURN;
				END_IF;

				C[K] := (C[I] - C[K]) / Dif;
			END_FOR;
		END_FOR;
	END_IF;
END_IF;
