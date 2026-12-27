FUNCTION_BLOCK TestLoadBanks
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    bytes : ByteLoadBank;
    longs : LongLoadBank;
    byteMasks : ByteSetReset := (Set_u8 := 16#02, Reset_u8 := 16#FB);
    longMasks : LongSetReset := (Set_u32 := 16#02000000, Reset_u32 := 16#FBFFFFFF);
    matches : ARRAY[-1..-1] OF LOAD_BANK;
    count : DINT;
END_VAR

(* Use equivalent 8-bit and 32-bit masks. An unregistered bank cannot be
   energised or de-energised. Bank -3 uses a mask; bank 5 uses an exact load. *)
IF bytes.Energise(8) OR bytes.DeEnergise(8) OR longs.Energise(8) OR longs.DeEnergise(8)
    OR NOT bytes.LoadForBank(-3, byteMasks) OR NOT longs.LoadForBank(-3, longMasks)
    OR NOT bytes.LoadExclusivelyForBank(5, 16#82) OR NOT longs.LoadExclusivelyForBank(5, 16#82000000) THEN
    failures := failures + 1;
END_IF;
(* Energising stages a new value. With commits disabled, the pending load
   must be visible through Energising while Energised and ENO remain clear. *)
IF NOT bytes.Energise(5) OR NOT longs.Energise(5) THEN failures := failures + 1; END_IF;
bytes(EN := FALSE);
longs(EN := FALSE);
IF bytes.ENO OR longs.ENO OR bytes.Energised <> 0 OR longs.Energised <> 0
    OR bytes.Energising <> 16#82 OR longs.Energising <> 16#82000000 THEN failures := failures + 1; END_IF;
(* Both banks match the pending load, but the array has only one slot at
   index -1. The result must still count both matches and store bank 5.
   Querying a load without the high bit should match only bank -3. *)
count := bytes.EnergisingBanks(matches);
IF count <> 2 OR matches[-1] <> 5 THEN failures := failures + 1; END_IF;
count := longs.EnergisingBanks(matches);
IF count <> 2 OR matches[-1] <> 5 THEN failures := failures + 1; END_IF;
count := bytes.BanksForLoad(16#02, matches);
IF count <> 1 OR matches[-1] <> -3 THEN failures := failures + 1; END_IF;
count := longs.BanksForLoad(16#02000000, matches);
IF count <> 1 OR matches[-1] <> -3 THEN failures := failures + 1; END_IF;

(* Commit the whole byte but only the highest bit of the long value.
   Neither bank matches that partial long load; committing the remaining
   bit on a later call must make both banks match. *)
bytes(EN := TRUE);
longs(EN := TRUE, Mask_u32 := 16#80000000);
IF NOT bytes.ENO OR NOT longs.ENO OR bytes.Energised <> 16#82 OR longs.Energised <> 16#80000000
    OR longs.Energising <> 16#02000000 THEN failures := failures + 1; END_IF;
count := bytes.EnergisedBanks(matches);
IF count <> 2 OR matches[-1] <> 5 THEN failures := failures + 1; END_IF;
count := longs.EnergisedBanks(matches);
IF count <> 0 THEN failures := failures + 1; END_IF;
longs(EN := TRUE, Mask_u32 := 16#FFFFFFFF);
count := longs.EnergisedBanks(matches);
IF NOT longs.ENO OR count <> 2 OR matches[-1] <> 5 THEN failures := failures + 1; END_IF;

(* De-energising the exact-load bank stages the inverse of its selection.
   Check the resulting committed masks and the change notification. *)
IF NOT bytes.DeEnergise(5) OR NOT longs.DeEnergise(5) THEN failures := failures + 1; END_IF;
bytes(EN := TRUE);
longs(EN := TRUE);
IF NOT bytes.ENO OR NOT longs.ENO OR bytes.Energised <> 16#7D OR longs.Energised <> 16#7DFFFFFF THEN
    failures := failures + 1;
END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
