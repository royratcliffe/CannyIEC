FUNCTION_BLOCK TestDIF
VAR_OUTPUT
    failures : INT;
END_VAR
VAR
    change : DIF;
END_VAR

change(IN := FALSE);
IF change.Q THEN failures := failures + 1; END_IF;
change(IN := TRUE);
IF NOT change.Q THEN failures := failures + 1; END_IF;
change(IN := TRUE);
IF change.Q THEN failures := failures + 1; END_IF;
change(IN := FALSE);
IF NOT change.Q THEN failures := failures + 1; END_IF;
change(IN := FALSE);
IF change.Q THEN failures := failures + 1; END_IF;
END_FUNCTION_BLOCK
