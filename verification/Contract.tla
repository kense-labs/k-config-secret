---- MODULE Contract ----
\* sync: 2a68a56796b52060ea533e36268df0939b714e59
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2a68a56
\* anchor accepted: verification/model.k:5@2a68a56
\* anchor post: verification/model.k:5@2a68a56
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,10,25}
Observed == {2,10,25}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2a68a56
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
