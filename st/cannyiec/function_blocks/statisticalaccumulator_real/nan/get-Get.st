(* --- Interface --- *)
{attribute 'analysis' := '-19'}
VAR
	quietNaN : DWORD := 16#7FC00000;
	pReal    : POINTER TO REAL;
END_VAR

(* --- Implementation --- *)
pReal := ADR(quietNaN);
NaN   := pReal^;
