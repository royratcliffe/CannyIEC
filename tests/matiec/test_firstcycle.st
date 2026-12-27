FUNCTION_BLOCK TestFirstCycle
VAR_OUTPUT
    failures : INT;
END_VAR
VAR
    first : FirstCycle;
END_VAR

first();
IF NOT first.Q THEN failures := failures + 1; END_IF;
first();
IF first.Q THEN failures := failures + 1; END_IF;
END_FUNCTION_BLOCK
