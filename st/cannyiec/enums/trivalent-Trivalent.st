(* --- Interface --- *)
{attribute 'qualified_only'}
{attribute 'strict'}
(* A proposition's situation in Situation Calculus.
   UDS diagnostic test status mapping:

   +-------------+-------+----------------------------+
   | State       | Value | UDS test status            |
   +-------------+-------+----------------------------+
   | unknown     | 0     | not tested / not available |
   | holding     | 1     | passed                     |
   | not_holding | 2     | failed                     |
   +-------------+-------+----------------------------+

   Unknown is distinct from known false. *)
TYPE Trivalent : (
		unknown := 0,
		holding,
		not_holding
	);
END_TYPE
