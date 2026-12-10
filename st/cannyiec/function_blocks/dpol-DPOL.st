(* --- Interface --- *)
{attribute 'analysis' := '-62'}
FUNCTION_BLOCK DPOL
VAR_INPUT
	EN : BOOL;
	(* Query abscissa at which the interpolating polynomial is evaluated *)
	XX : LREAL;
END_VAR
VAR_OUTPUT
	ENO : BOOL;
	(* Evaluated polynomial value; zero when N is outside the supported range *)
	YY  : LREAL;
END_VAR
VAR
	(* Number of interpolation samples; valid range is 1 through POLDIM *)
	N : DINT := 0;
	(* Original sample abscissae used to calculate C *)
	X : ARRAY[1..POLDIM] OF LREAL;
    (* Sample ordinates corresponding to X *)
    Y : ARRAY[1..POLDIM] OF LREAL;
	(* Newton divided-difference coefficients from POLINT *)
	C : ARRAY[1..POLDIM] OF LREAL;
	(* TRUE when N is within the supported range *and* all used abscissae are distinct *)
	Pol : BOOL := FALSE;
END_VAR

(* --- Implementation --- *)
IF EN AND Pol THEN
	ENO := POLYVL(XX, Ordinate => YY);
ELSE
	ENO := FALSE;
END_IF;
