---- MODULE Contract ----
\* sync: d9ae35f62e5c231e80acab8db2a9c30e35e9afcd
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@d9ae35f
\* anchor accepted: verification/model.k:5@d9ae35f
\* anchor post: verification/model.k:5@d9ae35f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {8}
Observed == {8}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@d9ae35f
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
