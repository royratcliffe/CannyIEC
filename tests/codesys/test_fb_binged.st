FUNCTION_BLOCK TestFBBinged
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    delayedByte : FB_BINGED;
    byteStep : INT;
    byteSince, now : TIME;
END_VAR

(* Keep the original output until the new byte has been present for at
   least 70 ms. ENO must coincide with acceptance of the new value. *)
now := TIME();
CASE byteStep OF
    0:
        delayedByte(bIng := 16#A5, tLatency := T#70MS);
        IF delayedByte.bEd <> 0 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        byteSince := now;
        byteStep := 1;
    1:
        delayedByte();
        IF delayedByte.ENO OR delayedByte.bEd <> 0 THEN
            IF delayedByte.bEd <> 16#A5 OR NOT delayedByte.ENO OR now - byteSince < T#70MS THEN
                failures := failures + 1;
            END_IF;
            byteStep := 2;
        END_IF;
    (* Give the timer a scan with matching input and output to re-arm.
       Then change and restore the input in one scan: neither call may
       accept that brief excursion or pulse ENO. *)
    2:
        delayedByte();
        IF delayedByte.bEd <> 16#A5 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        byteStep := 3;
    3:
        delayedByte(bIng := 16#5A);
        IF delayedByte.bEd <> 16#A5 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        delayedByte(bIng := 16#A5);
        IF delayedByte.bEd <> 16#A5 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        byteStep := 4;
    (* Zero is a valid update, not a sentinel. Check that it goes through
       the same delay and that ENO clears on the next unchanged call. *)
    4:
        delayedByte(bIng := 16#00);
        IF delayedByte.bEd <> 16#A5 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        byteSince := now;
        byteStep := 5;
    5:
        delayedByte();
        IF delayedByte.ENO OR delayedByte.bEd <> 16#A5 THEN
            IF delayedByte.bEd <> 0 OR NOT delayedByte.ENO OR now - byteSince < T#70MS THEN
                failures := failures + 1;
            END_IF;
            byteStep := 6;
        END_IF;
    6:
        delayedByte();
        IF delayedByte.bEd <> 0 OR delayedByte.ENO THEN failures := failures + 1; END_IF;
        byteStep := 7;
END_CASE;

finished := byteStep = 7;
END_FUNCTION_BLOCK
