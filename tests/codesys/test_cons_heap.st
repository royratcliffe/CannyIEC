FUNCTION_BLOCK TestConsHeap
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    heap : ConsHeap;
    head, first, second, other, recycled : CONS_REG;
    cell : POINTER TO ConsCell;
    seen : ARRAY[1..CONS_MAX] OF BOOL;
    i : DINT;
END_VAR

(* The nil sentinel is not a cell. Obtain live cells before exercising
   pointer access; a failed allocation ends this fixture as a failure. *)
IF heap.consp(CONS_NIL) OR heap.car(CONS_NIL) <> CONS_NIL OR heap.cdr(CONS_NIL) <> CONS_NIL
    OR heap.last(CONS_NIL) <> CONS_NIL THEN failures := failures + 1; END_IF;
first := heap.collect();
second := heap.collect();
other := heap.collect();
IF first = CONS_NIL OR second = first OR second = CONS_NIL OR other = CONS_NIL THEN
    failures := failures + 1;
    finished := TRUE;
    RETURN;
END_IF;
heap.rplaca(first, 42);
IF heap.consp(first, cell_adr => cell) THEN
    IF cell^.car <> 42 OR heap.car(first) <> 42 THEN failures := failures + 1; END_IF;
ELSE
    failures := failures + 1;
END_IF;
(* Build first -> second -> other using both prepend and append. The
   predecessor search must find the link to other but none for the head. *)
heap.append(head, second);
heap.cons(head, first);
heap.append(head, other);
IF head <> first OR heap.cdr(first) <> second OR heap.last(head) <> other
    OR NOT heap.find(head, first) OR NOT heap.find(head, other)
    OR heap.findp(head, other) <> second OR heap.findp(head, first) <> CONS_NIL THEN
    failures := failures + 1;
END_IF;
(* Removing a middle cell must reconnect its neighbours and detach it.
   Removing the head must then move the caller's head to the remaining cell. *)
IF NOT heap.remove(head, second) OR heap.cdr(first) <> other OR heap.cdr(second) <> CONS_NIL
    OR heap.find(head, second) OR heap.remove(head, second) THEN failures := failures + 1; END_IF;
IF NOT heap.remove(head, first) OR head <> other THEN failures := failures + 1; END_IF;
heap.rplacd(other, second);
IF heap.cdr(other) <> second THEN failures := failures + 1; END_IF;
heap.rplacd(other, CONS_NIL);
(* Release the cells, including a deliberate double release. Exhaust the
   free list to check that every slot is returned once, with both fields
   cleared, and that one further allocation returns nil. *)
heap.garbage(first);
heap.garbage(first);
heap.garbage(second);
heap.garbage(other);
FOR i := 1 TO CONS_MAX DO
    recycled := heap.collect();
    IF recycled = CONS_NIL THEN
        failures := failures + 1;
        EXIT;
    END_IF;
    IF seen[recycled] OR heap.car(recycled) <> CONS_NIL OR heap.cdr(recycled) <> CONS_NIL THEN
        failures := failures + 1;
    END_IF;
    seen[recycled] := TRUE;
END_FOR;
IF heap.collect() <> CONS_NIL THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
