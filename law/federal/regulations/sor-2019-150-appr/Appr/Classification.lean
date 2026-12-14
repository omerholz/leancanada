import Appr.Basic

/-!
# APPR ss. 10–12 • Disruption categories

The classification inputs are assessments supplied by a reviewer. They depend
on evidence about control, safety, direct attribution and reasonable mitigation.
Examples from the Canadian Transportation Agency are separate in Appr.Guidance.
-/

namespace Appr

/-- The three regulatory control regimes in ss. 10–12. -/
inductive ControlCategory where
  | outsideControl
  | withinControlSafety
  | withinControl
  deriving Repr, DecidableEq, BEq

/-- Section 1(1), "required for safety purposes". The exclusion concerns scheduled
maintenance in compliance with legal requirements. The separate definition of
mechanical malfunction concerns problems identified through such maintenance. -/
structure SafetyCauseFacts where
  requiredByLawOrPilotOrSMS : Bool
  isCompliantScheduledMaintenance : Bool
  deriving Repr, DecidableEq

def isRequiredForSafety (f : SafetyCauseFacts) : Bool :=
  f.requiredByLawOrPilotOrSMS && !f.isCompliantScheduledMaintenance

/-- Independent assessment of the current disruption under ss. 10(1), 11(1), 12(1).
For a within-control cause, supply the s. 1(1) safety assessment. -/
inductive CurrentCause where
  | outside
  | within (requiredForSafety : Bool)
  | insufficientEvidence
  deriving Repr, DecidableEq

def CurrentCause.category : CurrentCause → Option ControlCategory
  | .outside => some .outsideControl
  | .within true => some .withinControlSafety
  | .within false => some .withinControl
  | .insufficientEvidence => none

/-- Inputs for one link in ss. 10(2) and 11(2). The earlier disruption belongs
to the same carrier. Both conditions must be established to apply a deeming rule. -/
structure EarlierDisruption where
  kind : DisruptionKind
  directlyAttributable : Bool
  tookAllReasonableMeasures : Bool
  deriving Repr, DecidableEq

/-- Sections 10(2) and 11(2) only. A result of none means neither deeming
rule applies on the supplied evidence. The later event still needs assessment. -/
def deemedCategory (link : EarlierDisruption) (earlier : Option ControlCategory) :
    Option ControlCategory :=
  if link.kind == .denialOfBoarding || !link.directlyAttributable ||
      !link.tookAllReasonableMeasures then none
  else match earlier with
    | some .outsideControl => some .outsideControl
    | some .withinControlSafety => some .withinControlSafety
    | _ => none

/-- Give priority to an established deeming rule, then use the current event's
own facts. A final none signals insufficient evidence in the model. -/
def classifyLater (link : EarlierDisruption) (earlier : Option ControlCategory)
    (current : CurrentCause) : Option ControlCategory :=
  deemedCategory link earlier <|> current.category

/-- Conditional reading of s. 10(2). Each new delay may use the prior deemed
category. Direct causation and mitigation are assumed at *every* step. Evidence
for a real chain would have to be supplied separately for each step. -/
def delayChain (start : Option ControlCategory) : Nat → Option ControlCategory
  | 0 => start
  | n + 1 => classifyLater ⟨.delay, true, true⟩ (delayChain start n) .insufficientEvidence

/-- Case 13 compares two hypotheses for a flight with sequential, additive
delays. Neither rule is stated in ss. 10–12. They supply minutes to the s. 19(1)
amount table, without testing other prerequisites to compensation. -/
structure MultiCauseDelay where
  outsideControlMinutes : Minutes
  withinControlMinutes : Minutes
  deriving Repr, DecidableEq

def MultiCauseDelay.totalMinutes (m : MultiCauseDelay) : Minutes :=
  m.outsideControlMinutes + m.withinControlMinutes

/-- Hypothesis A counts only the delay attributed to ordinary carrier control. -/
def multiCauseControlDelay_perCauseOnly (m : MultiCauseDelay) : Minutes :=
  m.withinControlMinutes

/-- Hypothesis B counts the full delay when ordinary carrier control contributed. -/
def multiCauseControlDelay_cumulative (m : MultiCauseDelay) : Minutes :=
  if m.withinControlMinutes > 0 then m.totalMinutes else 0

end Appr
