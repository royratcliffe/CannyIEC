FUNCTION_BLOCK TestStashes
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    byteStage : ByteStash;
    wordStage : WordStash;
    longStage : LongStash;
    byteMasks : ByteSetReset := (Set_u8 := 16#02, Reset_u8 := 16#FD);
    wordMasks : WordSetReset := (Set_u16 := 16#0200, Reset_u16 := 16#FDFF);
    longMasks : LongSetReset := (Set_u32 := 16#02000000, Reset_u32 := 16#FDFFFFFF);
END_VAR

(* Use analogous masks at different byte positions to catch width or
   ordering mistakes. Set stages the bits, but a disabled call must
   neither publish them nor signal a commit. *)
IF byteStage.Set(16#81) <> 16#81 OR wordStage.Set(16#8101) <> 16#8101
    OR longStage.Set(16#81010101) <> 16#81010101 THEN failures := failures + 1; END_IF;
byteStage(EN := FALSE);
wordStage(EN := FALSE);
longStage(EN := FALSE);
IF byteStage.ENO OR wordStage.ENO OR longStage.ENO
    OR byteStage.Committed <> 0 OR wordStage.Committed <> 0 OR longStage.Committed <> 0 THEN
    failures := failures + 1;
END_IF;
(* Commit only the selected high bit. The remaining differences must
   stay pending. Reset preserves that high bit and reports the staged
   bits it clears. *)
IF byteStage.Commit(16#80) <> 16#80 OR wordStage.Commit(16#8000) <> 16#8000
    OR longStage.Commit(16#80000000) <> 16#80000000 THEN failures := failures + 1; END_IF;
IF byteStage.Committing <> 16#01 OR wordStage.Committing <> 16#0101
    OR longStage.Committing <> 16#01010101 THEN failures := failures + 1; END_IF;
IF byteStage.Reset(16#80) <> 16#01 OR wordStage.Reset(16#8000) <> 16#0101
    OR longStage.Reset(16#80000000) <> 16#01010101 THEN failures := failures + 1; END_IF;

(* Apply a combined set/reset mask. The returned mask includes the
   retained high bit as well as the newly set bit. An enabled call must
   publish the staged value and signal a change; repeating it without
   changing the value must clear ENO. *)
IF byteStage.Stash(byteMasks) <> 16#82 OR wordStage.Stash(wordMasks) <> 16#8200
    OR longStage.Stash(longMasks) <> 16#82000000 THEN failures := failures + 1; END_IF;
IF byteStage.Stashed <> 16#82 OR wordStage.Stashed <> 16#8200
    OR longStage.Stashed <> 16#82000000 THEN failures := failures + 1; END_IF;
byteStage(EN := TRUE);
wordStage(EN := TRUE);
longStage(EN := TRUE);
IF NOT byteStage.ENO OR NOT wordStage.ENO OR NOT longStage.ENO
    OR byteStage.Committed <> 16#82 OR wordStage.Committed <> 16#8200
    OR longStage.Committed <> 16#82000000 THEN failures := failures + 1; END_IF;
byteStage();
wordStage();
longStage();
IF byteStage.ENO OR wordStage.ENO OR longStage.ENO THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
