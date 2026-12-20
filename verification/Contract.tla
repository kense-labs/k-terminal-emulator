---- MODULE Contract ----
\* sync: 175f22c3a1d6ac83c3978cefa3fdb620975e926e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@175f22c
\* anchor accepted: verification/model.k:5@175f22c
\* anchor post: verification/model.k:5@175f22c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {13,14,15,16,17,18,19,20,21,22,23,24}
Observed == {13,14,15,16,17,18,19,20,21,22,23,24}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@175f22c
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
