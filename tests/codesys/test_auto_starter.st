FUNCTION_BLOCK TestAutoStarter
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    starter : AutoStarter;
    startStep : INT;
    startSince, now : TIME;
END_VAR

(* Follow the starter across simulator task scans. Measure elapsed time at the
   observed transitions rather than assuming an exact number of scans. *)
now := TIME();
CASE startStep OF
    (* Start idle and request engagement. Check that the first pulse
       starts at least 60 ms after the request and lasts at least 90 ms. *)
    0:
        starter(xEngage := FALSE, tEngaging := T#60MS, tStarting := T#90MS);
        IF starter.xStart THEN failures := failures + 1; END_IF;
        startStep := 1;
    1:
        starter(xEngage := TRUE);
        IF starter.xStart THEN failures := failures + 1; END_IF;
        startSince := now;
        startStep := 2;
    2:
        starter();
        IF starter.xStart THEN
            IF now - startSince < T#60MS THEN failures := failures + 1; END_IF;
            startSince := now;
            startStep := 3;
        END_IF;
    3:
        starter();
        IF NOT starter.xStart THEN
            IF now - startSince < T#90MS THEN failures := failures + 1; END_IF;
            startStep := 4;
        END_IF;
    (* With engagement still requested and no running feedback, the starter
       must try again. Running feedback during that retry must stop its pulse. *)
    4:
        starter();
        IF starter.xStart THEN
            startStep := 5;
            startSince := now;
        END_IF;
    5:
        starter(xRunning := TRUE);
        IF NOT starter.xStart THEN
            startStep := 6;
            startSince := now;
        ELSIF now - startSince >= T#60MS THEN
            failures := failures + 1;
            startStep := 11;
        END_IF;
    (* Keep the request high for longer than a full start cycle while
       running feedback is present. There must be no new pulse. *)
    6:
        starter();
        IF starter.xStart THEN failures := failures + 1; END_IF;
        IF now - startSince >= T#170MS THEN startStep := 7; END_IF;
    (* Clear both inputs, start again, then withdraw the request mid-pulse.
       Without running feedback, the starter must still stop and hold off
       throughout another 170 ms observation window. *)
    7:
        starter(xEngage := FALSE, xRunning := FALSE);
        IF starter.xStart THEN failures := failures + 1; END_IF;
        startStep := 8;
    8:
        starter(xEngage := TRUE);
        IF starter.xStart THEN
            startSince := now;
            startStep := 9;
        END_IF;
    9:
        starter(xEngage := FALSE);
        IF NOT starter.xStart THEN
            startSince := now;
            startStep := 10;
        ELSIF now - startSince >= T#60MS THEN
            failures := failures + 1;
            startStep := 11;
        END_IF;
    10:
        starter();
        IF starter.xStart THEN failures := failures + 1; END_IF;
        IF now - startSince >= T#170MS THEN startStep := 11; END_IF;
END_CASE;

finished := startStep = 11;
END_FUNCTION_BLOCK
