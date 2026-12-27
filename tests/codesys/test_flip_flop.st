FUNCTION_BLOCK TestFlipFlop
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    toggle : FLIP_FLOP;
END_VAR

(* The first rising edge sets Q. A repeated high input and the following
   falling edge must leave it latched. The second rising edge clears Q,
   showing that the low input re-armed the toggle. *)
toggle(IN := FALSE);
IF toggle.Q THEN failures := failures + 1; END_IF;
toggle(IN := TRUE);
IF NOT toggle.Q THEN failures := failures + 1; END_IF;
toggle(IN := TRUE);
IF NOT toggle.Q THEN failures := failures + 1; END_IF;
toggle(IN := FALSE);
IF NOT toggle.Q THEN failures := failures + 1; END_IF;
toggle(IN := TRUE);
IF toggle.Q THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
