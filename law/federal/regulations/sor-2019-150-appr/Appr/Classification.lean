import Appr.Basic

/-!
# Sections 10, 11, and 12 — Three-Tier Disruption Classification & Knock-On Chains

Models the exact statutory predicates of:
- Section 10(1) & 10(2): Situations outside carrier's control (+ knock-on rule)
- Section 11(1) & 11(2): Within carrier's control, required for safety purposes (+ knock-on rule)
- Section 12(1): Within carrier's control (not referred to in s. 11(1) or (2))

This module deliberately encodes the *literal* text of ss. 10–12 (without papering over gaps)
so Lean can surface:
1. The failed-mitigation classification gap in s. 10(2) / s. 11(2)
2. Unbounded knock-on chain recursion under s. 10(2)
3. Omission of an earlier *denial of boarding* from s. 10(2) and s. 11(2)
4. Multi-cause attribution ambiguity when a single disruption has both s. 10(1) and s. 12(1) causes
-/

namespace Appr

/-- The three regulatory control regimes under sections 10, 11, and 12. -/
inductive ControlCategory where
  | outsideControl          -- Section 10
  | withinControlSafety     -- Section 11
  | withinControl           -- Section 12
  deriving Repr, DecidableEq, BEq

/-- Section 1(1): `mechanical malfunction` and `required for safety purposes` both exclude
scheduled maintenance undertaken in compliance with legal requirements. -/
structure SafetyCauseFacts where
  requiredByLawOrPilotOrSMS : Bool
  identifiedInScheduledMaintenance : Bool
  deriving Repr, DecidableEq

def isRequiredForSafety (f : SafetyCauseFacts) : Bool :=
  f.requiredByLawOrPilotOrSMS && !f.identifiedInScheduledMaintenance

/--
Inductive representation of a causal chain of flight disruptions, mirroring the literal
wording of ss. 10(1)–(2), 11(1)–(2), and 12(1).
-/
inductive DisruptionCause where
  | directOutside                     -- s. 10(1)(a)–(l) etc.
  | directWithinControlSafety         -- s. 11(1)
  | directWithinControl               -- s. 12(1)
  /-- Directly attributable to an earlier disruption of kind `earlierKind` with cause `earlier`,
      where `mitigated` records whether the carrier took all reasonable measures to mitigate. -/
  | knockOn (earlierKind : DisruptionKind) (earlier : DisruptionCause) (mitigated : Bool)
  deriving Repr, DecidableEq

/--
Literal predicate for Section 10(1)–(2) applicability (`outsideControl`).
Notice two literal features of s. 10(2):
- Only applies when the earlier disruption is a `delay` or `cancellation` (NOT `denialOfBoarding`)!
- Only deems the disruption `outsideControl` if `mitigated = true`.
- Applies recursively if "considered to also be due to situations outside that carrier's control"
  feeds back into s. 10(2) for subsequent flights.
-/
def appliesSection10Literal : DisruptionCause → Bool
  | .directOutside => true
  | .knockOn .delay earlier true => appliesSection10Literal earlier
  | .knockOn .cancellation earlier true => appliesSection10Literal earlier
  | _ => false

/--
Literal predicate for Section 11(1)–(2) applicability (`withinControlSafety`).
Begins with "Subject to subsection 10(2)".
Notice s. 11(2) likewise covers only earlier `delay` or `cancellation`, not `denialOfBoarding`.
-/
def appliesSection11Literal (c : DisruptionCause) : Bool :=
  if appliesSection10Literal c then
    false
  else
    match c with
    | .directWithinControlSafety => true
    | .knockOn .delay earlier true => appliesSection11Literal earlier
    | .knockOn .cancellation earlier true => appliesSection11Literal earlier
    | _ => false

/--
Literal predicate for Section 12(1) applicability (`withinControl`).
"Subject to subsection 10(2), this section applies to a carrier when there is delay,
cancellation or denial of boarding that is within the carrier's control but is not referred
to in subsections 11(1) or (2)."

Critically, NOTHING in s. 10(2) or s. 12(1) explicitly deems a knock-on from an outside-control
event with `mitigated = false` to be "within the carrier's control".
-/
def appliesSection12Literal : DisruptionCause → Bool
  | .directWithinControl => true
  | _ => false

/--
Literal classification attempting to assign a `ControlCategory` from the explicit statutory
triggers in ss. 10, 11, and 12 without inventing an unwritten fallback rule.
Returns `none` when NO section's explicit trigger matches!
-/
def classifyLiteral (c : DisruptionCause) : Option ControlCategory :=
  if appliesSection10Literal c then some .outsideControl
  else if appliesSection11Literal c then some .withinControlSafety
  else if appliesSection12Literal c then some .withinControl
  else none

/--
Constructs an `n`-hop knock-on chain starting from a single weather event (`directOutside`),
where the carrier takes reasonable mitigation measures at each hop.
-/
def weatherKnockOnChain : Nat → DisruptionCause
  | 0 => .directOutside
  | n + 1 => .knockOn .delay (weatherKnockOnChain n) true

/--
Multi-cause flight delay scenario: a single flight's total delay is the sum of distinct
contributing causes (e.g., 2 hours outside control + 2 hours within carrier control = 4 hours).
SOR/2019-150 provides NO allocation or precedence rule for simultaneous s. 10(1) and s. 12(1) causes.
-/
structure MultiCauseDelay where
  outsideControlMinutes : Minutes
  safetyMinutes : Minutes
  withinControlMinutes : Minutes
  deriving Repr, DecidableEq

def MultiCauseDelay.totalMinutes (m : MultiCauseDelay) : Minutes :=
  m.outsideControlMinutes + m.safetyMinutes + m.withinControlMinutes

/-- Two plausible but conflicting interpretations of multi-cause delays when `total ≥ 3h`:
1. `dominantOrStrictPerCause`: only count minutes attributable to `withinControl` for s. 19;
2. `cumulativeIfAnyControl`: if total arrival delay ≥ 3h and carrier control contributed, apply s. 19 to total.
The regulation specifies neither! -/
def multiCauseControlDelay_perCauseOnly (m : MultiCauseDelay) : Minutes :=
  m.withinControlMinutes

def multiCauseControlDelay_cumulative (m : MultiCauseDelay) : Minutes :=
  if m.withinControlMinutes > 0 then m.totalMinutes else 0

end Appr
