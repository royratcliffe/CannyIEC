FUNCTION_BLOCK TestRegisteredInterfaces IMPLEMENTS IRegressionProbe
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    entries : RegisteredInterfaces;
    probe : IRegressionProbe;
    item, expected : __SYSTEM.IQueryInterface;
    flags, cursor : USINT;
    ok : BOOL;
END_VAR

(* The fixture implements the probe interface itself. An empty list must
   clear the cursor and outputs, and neither null registration nor removal
   of a missing interface may succeed. *)
probe := THIS^;
expected := probe;
ok := entries.HasNext(cursor, itf => item, flags => flags);
IF ok OR item <> 0 OR flags <> 0 OR cursor <> 0
    OR entries.RegisterInterface(0) OR entries.UnregisterInterface(probe, 1) THEN
    failures := failures + 1;
END_IF;
(* The same interface may be registered with different flags. Registering
   an existing pair moves it to the end rather than adding a duplicate,
   so iteration must yield flags 2 then 1 and stop. *)
IF NOT entries.RegisterInterface(probe, 1) OR NOT entries.RegisterInterface(probe, 2)
    OR NOT entries.RegisterInterface(probe, 1) THEN failures := failures + 1; END_IF;
ok := entries.HasNext(cursor, itf => item, flags => flags);
IF NOT ok OR item <> expected OR flags <> 2 OR cursor = 0 THEN failures := failures + 1; END_IF;
ok := entries.HasNext(cursor, itf => item, flags => flags);
IF NOT ok OR item <> expected OR flags <> 1 THEN failures := failures + 1; END_IF;
ok := entries.HasNext(cursor, itf => item, flags => flags);
IF ok OR item <> 0 OR flags <> 0 OR cursor <> 0 THEN failures := failures + 1; END_IF;
(* Removing the pair with flags 2 must leave the pair with flags 1 intact.
   A second removal of the same pair must report that it is absent. *)
IF NOT entries.UnregisterInterface(probe, 2) OR entries.UnregisterInterface(probe, 2) THEN
    failures := failures + 1;
END_IF;
ok := entries.HasNext(cursor, itf => item, flags => flags);
IF NOT ok OR item <> expected OR flags <> 1 THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
