PROGRAM Tests
VAR
    difTest : TestDIF;
    firstCycleTest : TestFirstCycle;
    isignbitTest : TestISIGNBIT;
    lowPassTest : TestLowPass;
    failures : INT;
END_VAR

difTest();
firstCycleTest();
isignbitTest();
lowPassTest();
failures := difTest.failures + firstCycleTest.failures
    + isignbitTest.failures + lowPassTest.failures;
END_PROGRAM

CONFIGURATION TestConfig
    RESOURCE TestResource ON PLC
        TASK TestTask(INTERVAL := T#100ms, PRIORITY := 0);
        PROGRAM TestInstance WITH TestTask : Tests;
    END_RESOURCE
END_CONFIGURATION
