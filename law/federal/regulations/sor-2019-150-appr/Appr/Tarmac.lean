import Appr.Basic

/-!
# Sections 8 and 9 — Tarmac Delay Obligations & Passenger Disembarkation

Models:
- Section 8(1)–(2): Tarmac treatment obligations (no geographic restriction)
- Section 9(1)–(4): Tarmac disembarkation at Canadian airports (3h rule, 3h45 take-off exception)

Highlights:
- Section 9(2) allows withholding disembarkation "after the flight has landed" if "take-off"
  is likely within 3h45, without restricting this to a continuing flight for the disembarking passengers.
- Section 9(1)(a) vs. 9(2) temporal boundary when an imminent take-off estimate slips past 3h45
  after the 3-hour mark has already passed.
-/

namespace Appr

inductive TarmacPhase where
  | beforeTakeOff  -- doors closed for take-off (s. 9(1)(a))
  | afterLanding   -- flight has landed (s. 9(1)(b))
  deriving Repr, DecidableEq, BEq

structure TarmacState where
  atCanadianAirport : Bool
  phase : TarmacPhase
  elapsedMinutes : Minutes
  /-- Is it likely that take-off (of the aircraft) will occur `< 3h45` (225 min) from start? -/
  likelyTakeOffBefore3h45 : Bool
  /-- Is the passenger at their final destination (i.e. not continuing on the next take-off)? -/
  atPassengersFinalDestination : Bool
  canContinueSection8Treatment : Bool
  disembarkationPossible : Bool -- s. 9(4): safety, security, ATC, customs
  earlierDisembarkationFeasible : Bool -- s. 9(1)(b) "or at any earlier time if it is feasible"
  deriving Repr, DecidableEq

/-- Section 8 applies on ANY tarmac delay (foreign or Canadian airport). -/
def section8Applies (_s : TarmacState) : Bool := true

/--
Section 9(2) literal exception ("Take-off imminent"):
"a carrier is not required to provide an opportunity for passengers to disembark if it is
likely that take-off will occur less than three hours and 45 minutes after the doors of the
aircraft are closed for take-off *or after the flight has landed* and the carrier is able to
continue to provide the standard of treatment referred to in section 8."

Note: The literal text checks neither `phase == .beforeTakeOff` nor `¬atPassengersFinalDestination`!
-/
def section9_2_excusedLiteral (s : TarmacState) : Bool :=
  s.likelyTakeOffBefore3h45 && s.canContinueSection8Treatment

/--
Section 9(1), (2), (4) literal obligation to provide an opportunity to disembark.
-/
def mustAllowDisembarkationLiteral (s : TarmacState) : Bool :=
  if !s.atCanadianAirport then false
  else if !s.disembarkationPossible then false   -- s. 9(4)
  else if section9_2_excusedLiteral s then false -- s. 9(2)
  else
    match s.phase with
    | .beforeTakeOff => s.elapsedMinutes ≥ hours 3
    | .afterLanding  => s.elapsedMinutes ≥ hours 3 || s.earlierDisembarkationFeasible

/--
Temporal check modeling the 3h00 -> 3h45 slip:
At `t = 180 min`, `likelyTakeOff = 220 < 225` so s. 9(2) excuses disembarkation at the exact
3-hour mark. At `t = 215 min`, take-off slips to `230 ≥ 225`.
Under a point-in-time reading of s. 9(1)(a) ("three hours after..."), `elapsed == 180` is false
at `t = 215`, leaving an ambiguity on whether disembarkation is immediate or unaddressed.
-/
def pointInTimeReading_s9_1_a (s : TarmacState) : Bool :=
  s.atCanadianAirport && s.disembarkationPossible &&
  !section9_2_excusedLiteral s &&
  s.phase == .beforeTakeOff && s.elapsedMinutes == hours 3

end Appr
