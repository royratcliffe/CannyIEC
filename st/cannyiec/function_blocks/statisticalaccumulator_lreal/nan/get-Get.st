(* --- Interface --- *)
{attribute 'analysis' := '-19'}
VAR
	quietNaN : LWORD := 16#7FF8_0000_0000_0000;
	pLReal   : POINTER TO LREAL;
END_VAR

(* --- Implementation --- *)
pLReal := ADR(quietNaN);
NaN    := pLReal^;
