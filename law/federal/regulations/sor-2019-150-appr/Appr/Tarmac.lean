import Appr.Basic

/-!
# APPR ss. 8–9 • Opportunity to disembark

Each state describes passengers still confined during a tarmac delay. Section 8
treatment is a prerequisite to the s. 9(2) exception. Its individual services,
medical assistance and the priority order in s. 9(3) are outside this model.
The question here is whether to offer disembarkation at the observation time.
-/

namespace Appr

inductive TarmacPhase where
  | beforeTakeOff
  /-- Is the next takeoff of this aircraft part of this passenger's journey? -/
  | afterLanding (passengerContinues : Bool)
  deriving Repr, DecidableEq

structure TarmacState where
  atCanadianAirport : Bool
  phase : TarmacPhase
  /-- Minutes since door closure for takeoff, or since landing. -/
  elapsedMinutes : Minutes
  /-- A single forecast, in minutes from the same origin, stands in for likelihood.
      Use none if no takeoff is anticipated. Ignore stale estimates. -/
  expectedTakeoff : Option Minutes
  canContinueSection8Treatment : Bool
  disembarkationPossible : Bool  -- s. 9(4)
  earlierDisembarkationFeasible : Bool  -- s. 9(1)(b)
  deriving Repr, DecidableEq

/-- Section 9(2) uses a strict bound in both languages. The inclusive alternative
follows the CTA guide's explanation in section 4. Its annex reproduces the strict text.
https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide -/
inductive TakeoffCutoff where
  | strict
  | inclusive
  deriving Repr, DecidableEq

/-- Two readings of whose takeoff counts after landing in s. 9(2). -/
inductive TakeoffScope where
  | aircraft
  | passenger
  deriving Repr, DecidableEq

/-- Section 9(2). A carrier must be able to continue s. 8 treatment throughout. -/
def imminentTakeoff (s : TarmacState) (cutoff : TakeoffCutoff) (scope : TakeoffScope) : Bool :=
  let relevant := match scope, s.phase with
    | .passenger, .afterLanding false => false
    | _, _ => true
  match s.expectedTakeoff with
  | none => false
  | some estimate =>
    relevant && s.canContinueSection8Treatment && s.elapsedMinutes ≤ estimate &&
      match cutoff with
      | .strict => estimate < hours 3 + 45
      | .inclusive => estimate ≤ hours 3 + 45

/-- Sections 9(1), (2), (4). By default the duty persists from three hours onward.
The alternative tests s. 9(1)(a) at exactly three hours only, a hypothesis for
comparison when a forecast changes. The post-landing rule remains the same. -/
def mustOfferDisembarkation (s : TarmacState) (cutoff : TakeoffCutoff := .strict)
    (scope : TakeoffScope := .aircraft) (atThreeHoursOnly : Bool := false) : Bool :=
  s.atCanadianAirport && s.disembarkationPossible && !imminentTakeoff s cutoff scope &&
    match s.phase with
    | .beforeTakeOff =>
      if atThreeHoursOnly then s.elapsedMinutes == hours 3 else s.elapsedMinutes ≥ hours 3
    | .afterLanding _ => s.elapsedMinutes ≥ hours 3 || s.earlierDisembarkationFeasible

/-- Common pre-takeoff conditions for the timing comparisons in case 14. -/
def departureObservation (elapsed estimate : Minutes) : TarmacState := {
  atCanadianAirport := true
  phase := .beforeTakeOff
  elapsedMinutes := elapsed
  expectedTakeoff := some estimate
  canContinueSection8Treatment := true
  disembarkationPossible := true
  earlierDisembarkationFeasible := false
}

/-- Compare s. 9(2) with the guide at the same three-hour observation. -/
def offerAtThreeHours (cutoff : TakeoffCutoff) (estimate : Minutes) : Bool :=
  mustOfferDisembarkation (departureObservation (hours 3) estimate) cutoff

end Appr
