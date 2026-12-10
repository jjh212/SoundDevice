# STEP04 — R20 baseline recheck and initial pre-roll generation mapping

2026-12-10: designer console reports original E02 installed hash match, 72 frames at 48 kHz PCM16 stereo, four R20 trials passed (4,320,000/4,320,000 frames, 90 seconds). Raw ETL not independently inspected for this recheck.

Field 07 ZIP DF70B43615C428651104B72AF0FAC3DA1C8A853E6231D78921E395DD88737BCB: six boundary events, no malformed/lost events, first raw packet 1 before RUN and second raw packet 1 during RUN, both current=next=0; second fails branch 13 (slot valid), before P1. Prior driver restored. Product fd9ecd00092068198b46a0dbe24d867d2d7d2129 changes only PcmDelivery.cpp versus c2bf59690ca9f57a3abbeb0d292d126b73c0c5fc. Initial full pre-RUN raw packet 1 maps to acquisition generation 0 only under the explicit startup conditions; subsequent RUN packet 1 retains normal mapping and duplicate protection. Actual payload correctness remains to be tested without relaxing gates.

Reuse prior driver intermediates and both hash-verified user EXEs. Exact single driver blob change; unchanged ABI, names, acquisition and comparison gates. One incremental Field run, no user rebuild. STEP04 HOLD; STEP05 not approved until actual results and independent verification.
