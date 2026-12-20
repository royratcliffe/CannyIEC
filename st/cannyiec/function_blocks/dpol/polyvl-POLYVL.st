(* --- Interface --- *)
{attribute 'analysis' := '-180'}
METHOD POLYVL : BOOL
VAR_INPUT
	(* Query abscissa at which the interpolating polynomial is evaluated *)
	Abscissa : LREAL;
END_VAR
VAR_OUTPUT
	(* Evaluated polynomial value; zero when N is outside the supported range *)
	Ordinate : LREAL;
END_VAR

(* --- Implementation --- *)
POLYVL := DPOLVL(Abscissa, N, X, C, YY => Ordinate);
