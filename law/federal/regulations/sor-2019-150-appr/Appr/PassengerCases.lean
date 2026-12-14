import Appr.Compensation

/-!
# Passenger scenarios under the pinned APPR

Each pair uses one record and varies the specified fact. The event records presuppose
an affected passenger on a covered flight. For a denied boarding, the facts establishing
s. 1(3) are assumed. The cases describe the modeled APPR minimum before any more
favourable tariff. An observed outcome need not show that a carrier fulfilled every duty.
-/

namespace Appr.Issues

/-- Case 8. A large carrier cancels a flight within its control. The qualifying
replacement departs outside nine hours and arrives twelve hours late. -/
def cancellation (notice : Minutes) : DisruptionEvent := {
  carrier := .large
  category := .withinControl
  kind := .cancellation
  noticeBeforeDeparture := notice
  departureDelay := 0
  outcome := .arrived (hours 12 : Int)
  passengerDesiresAlternate := true
  waitAfterOrigDeparture := hours 12
  expectsOvernightWait := true
  treatmentWouldDelayFurther := false
  canRebookOwnWithin9h := false
  canRebookAnyWithin48h := true
  canRebookOwnWithin48h := true
  alternatesAccommodateNeeds := true
  strandedMidTripPointless := false
}

/-- Cases 3 and 16. A single-leg trip with a qualifying same-airport flight on
another carrier under s. 17(1)(a)(ii). No own or partner flight is available within
nine hours. The other carrier can have a shorter journey and arrive early or on time.
The offer fails the passenger's needs test under s. 17(2) for a reason independent
of arrival time. Travel and receipt of a ticket refund are distinct observations. -/
def deniedBoarding (outcome : TripOutcome) : DisruptionEvent := {
  cancellation 0 with
  kind := .denialOfBoarding
  outcome := outcome
  waitAfterOrigDeparture := 0
  expectsOvernightWait := false
  alternatesAccommodateNeeds := false
}

/-- Sections 12(4), 17(2), 20(1), (3). Only a qualifying completed refund
reaches the open question about a minimum without an arrival. -/
theorem issue_03_s20_refund_and_arrival_evidence :
    let e := deniedBoarding .refunded
    e.kind = .denialOfBoarding ∧
    triggersSection20 e = true ∧
    hasRefundRight e = true ∧
    resolveSection17 e = .refundUnusedPortion ∧
    section20Compensation e = .refundUnresolved ∧
    section20Compensation { e with outcome := .refundRequested } = .refundPending ∧
    section20Compensation { e with outcome := .pending 360 } = .estimated 1800 ∧
    section20Compensation { e with outcome := .missingEvidence } = .missingEvidence ∧
    section20Compensation { e with alternatesAccommodateNeeds := true } = .missingEvidence := by
  decide

/-- Case 4. No qualifying own or partner departure in the first 48 hours. The
passenger is still at the origin and asks for a refund before fallback confirmation. -/
def outsideCancellation : DisruptionEvent := {
  cancellation 0 with
  category := .outsideControl
  outcome := .refundRequested
  canRebookOwnWithin48h := false
  canRebookAnyWithin48h := false
  waitAfterOrigDeparture := hours 50
}

/-- Sections 10(3)(c)–(d), 15(1), 16, 18(1.1)–(1.4). Holding all other facts
fixed, only the cancellation opens the modeled refund choice. The treatment
and volunteer triggers are assessed separately from the right to rebooking. -/
theorem issue_04_s18_outside_control_refund_choice :
    let c := outsideCancellation
    let d := { c with kind := DisruptionKind.denialOfBoarding }
    c.kind = .cancellation ∧ c.category = .outsideControl ∧
    c.canRebookOwnWithin48h = false ∧ c.fallbackConfirmed = false ∧
    hasRefundRight c = true ∧ resolveSection18 c = .refundUnusedPortion ∧
    hasRefundRight d = false ∧ resolveSection18 d = .anyCarrierSameOrNearbyUnbounded ∧
    mustAskForVolunteers d = false ∧ entitledAnyTreatment d = false ∧
    entitledAnyTreatment c = false := by
  decide

/-- Sections 18(1.1)–(1.3). A prior confirmation closes the election. A timely
choice when stranded on a purposeless trip also changes the return obligation. -/
theorem fallbackConfirmationCutoff :
    let c := outsideCancellation
    let late := { c with fallbackConfirmed := true }
    hasRefundRight late = false ∧
    resolveSection18 late = .anyCarrierSameOrNearbyUnbounded ∧
    hasRefundRight { c with canRebookOwnWithin48h := true } = false ∧
    resolveSection18 { c with strandedMidTripPointless := true } = .refundFullAndReturnFlight ∧
    hasRefundRight { c with outcome := .missingEvidence } = true ∧
    resolveSection18 { c with outcome := .missingEvidence } = .anyCarrierSameOrNearbyUnbounded := by
  decide

/-- Sections 12(3)(d), 17(2), 19(1)–(2). For each carrier size the same
cancellation and unmet needs support two observed outcomes. Compare only
inconvenience amounts. Net cost would also depend on fares and transport costs. -/
theorem issue_06_s19_cancellation_outcomes (size : CarrierSize) :
    let fly := { cancellation 120 with carrier := size, alternatesAccommodateNeeds := false }
    let refund := { fly with outcome := TripOutcome.refunded }
    fly.kind = .cancellation ∧ fly.carrier = size ∧ fly.outcome = .arrived 720 ∧
    hasRefundRight fly = true ∧ hasRefundRight refund = true ∧
    resolveSection17 refund = .refundUnusedPortion ∧
    section19Compensation fly = .amount (if size == .large then 1000 else 500) ∧
    section19Compensation refund = .amount (if size == .large then 400 else 125) ∧
    section19Compensation { fly with outcome := .refundRequested } = .refundPending := by
  cases size <;> decide

/-- Sections 12(2)(c)–(d), 17(2), 19(1)–(2). Use departure delay for the
three-hour rebooking test. Only the passenger who flew has an actual arrival. -/
theorem issue_07_s19_delay_outcomes :
    let fly := { cancellation 240 with
      kind := DisruptionKind.delay, departureDelay := hours 3, outcome := TripOutcome.arrived 60
      canRebookOwnWithin9h := true, waitAfterOrigDeparture := hours 3
      expectsOvernightWait := false, alternatesAccommodateNeeds := false }
    let refund := { fly with outcome := TripOutcome.refunded }
    fly.notifiedArrivalDelayed = true ∧
    hasRefundRight fly = true ∧ hasRefundRight refund = true ∧
    section19Compensation fly = .amount 0 ∧
    section19Compensation refund = .amount 400 ∧
    section19Compensation { refund with notifiedArrivalDelayed := false } = .notEligible ∧
    hasRefundRight { refund with departureDelay := 179 } = false := by
  decide

/-- Sections 19(1)–(2). The comparison in cases 6 and 7 changes direction
at the tier boundaries for both sizes. Here d belongs to the flown alternative.
This compares amount tables only, without assuming either outcome is available. -/
theorem refundTierComparison (c : CarrierSize) (d : Int) :
    let refund := section19_2_refundAmount c
    let arrival := section19_1_amount c d
    (refund > arrival ↔ d < 180) ∧
    (refund = arrival ↔ 180 ≤ d ∧ d < 360) ∧
    (refund < arrival ↔ 360 ≤ d) := by
  cases c <;> simp only [section19_2_refundAmount, section19_1_amount, hours, CAD]
  all_goals
    by_cases h3 : d < ((3 * 60 : Nat) : Int) <;>
      by_cases h6 : d < ((6 * 60 : Nat) : Int) <;>
      by_cases h9 : d < ((9 * 60 : Nat) : Int) <;>
      simp only [h3, h6, h9, ite_true, ite_false] <;> simp <;> omega

/-- Sections 12(3)(b), 14(1)–(3). In this scenario the unique adjacent pair
losing both treatment duties is 719 and 720 minutes of notice. -/
theorem issue_08_s14_notice_threshold (m : Nat) :
    (entitledFoodAndCommDelayCancel (cancellation m) = true ∧
     entitledHotelDelayCancel (cancellation m) = true ∧
     entitledFoodAndCommDelayCancel (cancellation (m + 1)) = false ∧
     entitledHotelDelayCancel (cancellation (m + 1)) = false) ↔ m = 719 := by
  change (decide (m < 720) && true && true) = true ∧
    (decide (m < 720) && true && true) = true ∧
    (decide (m + 1 < 720) && true && true) = false ∧
    (decide (m + 1 < 720) && true && true) = false ↔ m = 719
  simp
  omega

/-- Sections 12(3)(c)–(d), 17(1)(a)(ii), 19(1). The same minute of notice
leaves both the rebooking duty and the inconvenience amount unchanged. -/
theorem noticeThresholdControls :
    resolveSection17 (cancellation 719) = .anyCarrierSameAirportWithin48h ∧
    resolveSection17 (cancellation 720) = .anyCarrierSameAirportWithin48h ∧
    section19Compensation (cancellation 719) = .amount 1000 ∧
    section19Compensation (cancellation 720) = .amount 1000 := by
  decide

/-- Sections 12(3)(d), 19(3), 3(3). Notice at 14 days is in range.
The request deadline and actual payment under a second regime are separate gates. -/
theorem compensationPrerequisites :
    let e := cancellation (days 14)
    section19Compensation e = .amount 1000 ∧
    section19Compensation (cancellation (days 14 + 1)) = .notEligible ∧
    section19Compensation { e with timelyClaim := false } = .notEligible ∧
    section19Compensation { e with outcome := .missingEvidence } = .missingEvidence ∧
    section20Compensation { deniedBoarding (.arrived 360) with otherRegime := .eligible }
      = .amount 1800 ∧
    section20Compensation { deniedBoarding (.arrived 360) with otherRegime := .alreadyPaid }
      = .notEligible := by
  decide

/-- Section 20(1)(a). Two candidate readings differ on early and on-time arrivals.
The positive one-minute control falls in the first tier under either reading. -/
theorem issue_16_s20_early_and_on_time :
    let early := deniedBoarding (.arrived (-30))
    let onTime := deniedBoarding (.arrived 0)
    let late := deniedBoarding (.arrived 1)
    section20Compensation early .signedOffset = .amount 900 ∧
    section20Compensation early .positiveDelay = .amount 0 ∧
    section20Compensation onTime .signedOffset = .amount 900 ∧
    section20Compensation onTime .positiveDelay = .amount 0 ∧
    section20Compensation late .signedOffset = .amount 900 ∧
    section20Compensation late .positiveDelay = .amount 900 := by
  decide

/-- Sections 13(2), 15(4), 18.1(1), 18.2(1). Examples for the partial checks. -/
theorem serviceControls :
    updateOutstanding .delay 29 0 false false = false ∧
    updateOutstanding .delay 30 0 false false = true ∧
    updateOutstanding .delay 30 0 true false = false ∧
    updateOutstanding .delay 30 0 false true = false ∧
    updateOutstanding .delay 60 1 false false = true ∧
    boardingPriority true true false false < boardingPriority false true false false ∧
    boardingPriority false true false false < boardingPriority false false true false ∧
    boardingPriority false false true false < boardingPriority false false false true ∧
    boardingPriority false false false true < boardingPriority false false false false ∧
    additionalServiceRefund 20 true true false = 0 ∧
    additionalServiceRefund 20 true true true = 20 ∧
    additionalServiceRefund 20 true false false = 20 ∧
    validRefundMethod true true false false false = true ∧
    validRefundMethod true false true true true = true ∧
    validRefundMethod true false true false true = false ∧
    validRefundMethod false true true true true = false := by
  decide

end Appr.Issues
