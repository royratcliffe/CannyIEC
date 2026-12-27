FUNCTION_BLOCK TestRingBuffer
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    queue : ring_buf(udiCapacity := 4);
    size : RING_BUF_SIZE;
    offset : RING_BUF_BASE;
    zone : ring_buf_zone;
END_VAR

(* Start from a negative base to distinguish positions stored in the zone
   from the offsets returned by the head and tail helpers. The claim is
   their difference. Clamping may shorten the claim but never grow it. *)
ring_buf_zone_reset(zone, -5);
IF zone.base <> -5 OR ring_buf_zone_head(zone) <> 0 OR ring_buf_zone_tail(zone) <> 0
    OR ring_buf_zone_claim(zone) <> 0 THEN failures := failures + 1; END_IF;
zone.head := 1;
zone.tail := -2;
size := ring_buf_zone_head(zone);
IF size <> 6 OR ring_buf_zone_tail(zone) <> 3 OR ring_buf_zone_claim(zone) <> 3 THEN
    failures := failures + 1;
END_IF;
ring_buf_clamp(size, 4);
ring_buf_clamp(size, 5);
IF size <> 4 THEN failures := failures + 1; END_IF;

(* A new four-slot queue has no data to claim. Claiming more than four
   slots for writing must reserve at most the capacity. *)
IF NOT queue.is_empty OR queue.is_full OR queue.used_space <> 0 OR queue.free_space <> 4 THEN
    failures := failures + 1;
END_IF;
size := queue.get_claim(3, offset => offset);
IF size <> 0 OR offset <> 0 THEN failures := failures + 1; END_IF;

size := queue.put_claim(10, offset => offset);
IF size <> 4 OR offset <> 0 OR NOT queue.is_full THEN failures := failures + 1; END_IF;
(* Reject acknowledging more than was claimed. Acknowledging only three
   releases the unused reservation so the last slot can be claimed again. *)
IF queue.put_ack(5) OR NOT queue.put_ack(3) THEN failures := failures + 1; END_IF;
IF queue.used_space <> 3 OR queue.free_space <> 1 THEN failures := failures + 1; END_IF;
size := queue.put_claim(2, offset => offset);
IF size <> 1 OR offset <> 3 OR NOT queue.put_ack(1) THEN failures := failures + 1; END_IF;

(* The same over- and partial-acknowledgement rules apply to reads.
   After using the last physical slot, both ends must wrap to offset zero. *)
size := queue.get_claim(4, offset => offset);
IF size <> 4 OR offset <> 0 THEN failures := failures + 1; END_IF;
IF queue.get_ack(5) OR NOT queue.get_ack(2) THEN failures := failures + 1; END_IF;
size := queue.get_claim(4, offset => offset);
IF size <> 2 OR offset <> 2 OR NOT queue.get_ack(2) THEN failures := failures + 1; END_IF;
size := queue.put_claim(2, offset => offset);
IF size <> 2 OR offset <> 0 OR NOT queue.put_ack(2) THEN failures := failures + 1; END_IF;
size := queue.get_claim(2, offset => offset);
IF size <> 2 OR offset <> 0 OR NOT queue.get_ack(2) THEN failures := failures + 1; END_IF;

(* Resetting to a non-zero logical base still starts at physical offset
   zero. A zero acknowledgement cancels the write without adding data. *)
queue.reset(base := 20);
size := queue.put_claim(1, offset => offset);
IF size <> 1 OR offset <> 0 OR NOT queue.put_ack(0) OR NOT queue.is_empty
    OR queue.free_space <> 4 THEN
    failures := failures + 1;
END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
