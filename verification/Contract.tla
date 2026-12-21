---- MODULE Contract ----
\* sync: 9bd6a8b09b2c173e7b7f6c161723e3824b626c91
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@9bd6a8b
\* anchor accepted: verification/model.k:5@9bd6a8b
\* anchor post: verification/model.k:5@9bd6a8b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {8}
Observed == {8}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@9bd6a8b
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
