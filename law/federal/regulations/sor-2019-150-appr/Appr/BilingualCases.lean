import Appr.Bilingual

/-! # Cases 17–23. Conditional comparisons on shared facts (see `bilingual-review.md`). -/

namespace Appr.Issues
open Appr.Bilingual

/-- Section 18.1(2). The difference between the whole-portion hypothesis
and the fare-difference reading is exactly the lower fare. -/
theorem issue_17_bilingual_s18_1_2_lower_class_refund (d : Downgrade) :
    d.wholePortionHypothesis = d.fareDifference + d.lower := by
  exact (Nat.sub_add_cancel d.ordered).symm

/-- Section 18.1(2). EN and the French CTA guide both use the first amount. -/
theorem issue_17_example :
    let d : Downgrade := ⟨1200, 400, by decide⟩
    d.fareDifference = 800 ∧ d.wholePortionHypothesis = 1200 := by decide

/-- Section 27(1). A hypothetical public one-way fare, Toronto–Montréal–Paris. -/
def torontoParisAd : PriceAd where
  origin := "YYZ"
  originInCanada := true
  connections := ["YUL"]
  destination := "CDG"
  activity := none
  interactive := true
  pointsToCompleteInfo := true

/-- Section 28(1)(f). Assume a published mandatory fee at the destination.
This example makes no claim about actual airport fees. -/
def arrivalCharge : Charge where
  airport := "CDG"
  published := true
  collectedByAdvertiser := false
  mandatoryForPassenger := true

/-- Sections 27(1), 28(1)(f) and 28(5). The readings differ at the destination,
agree at the connection and both exempt a qualifying noninteractive ad. -/
theorem issue_18_bilingual_s28_1_f_arrival_tax_divergence :
    let ad := torontoParisAd
    let fee := arrivalCharge
    let connection := { fee with airport := "YUL" }
    let printAd := { ad with interactive := false }
    ad.covered .en = true ∧ ad.covered .fr = true ∧
    ad.mustInclude .en fee = false ∧ ad.mustInclude .fr fee = true ∧
    ad.mustInclude .en connection = true ∧ ad.mustInclude .fr connection = true ∧
    printAd.mustInclude .en connection = false ∧ printAd.mustInclude .fr fee = false ∧
    { printAd with pointsToCompleteInfo := false }.mustInclude .fr fee = true ∧
    { ad with origin := "BOS", originInCanada := false }.mustInclude .fr fee = false ∧
    ad.mustInclude .fr { fee with published := false } = false ∧
    ad.mustInclude .fr { fee with collectedByAdvertiser := true } = false ∧
    ad.mustInclude .fr { fee with mandatoryForPassenger := false } = false := by decide

/-- Sections 17(1)(a)(i) and 18(1), evaluated separately. A cancellation
at 08:00 allows a passenger at the gate at 09:00 to catch the next flight
at 10:00 instead of noon. All times are minutes from midnight. -/
def earlierOffer : FlightOffer where
  original := 720
  decision := 480
  readyAtGate := 540
  gateCloses := 585
  departure := 600
  seatAvailable := true

/-- Sections 17(1)(a)(i) and 18(1). Characterize the disagreement for any
window length. It requires a boardable earlier flight within the window. -/
theorem issue_19_window_disagreement (f : FlightOffer) (w : Minutes) :
    f.withinWindow .symmetric w ≠ f.withinWindow .forward w ↔
      f.feasible = true ∧ (f.departure - f.original).natAbs ≤ w ∧ f.departure < f.original := by
  by_cases h : f.original ≤ f.departure
  · simp [FlightOffer.withinWindow, h, Int.not_lt.mpr h]
  · simp [FlightOffer.withinWindow, h, Int.lt_of_not_ge h]

/-- Sections 17(1)(a)(i) and 18(1). Earlier departures distinguish the
two window readings. Both admit an available flight at the original time. -/
theorem issue_19_bilingual_rebooking_earlier_flight :
    let f := earlierOffer
    let onTime := { f with gateCloses := 705, departure := f.original }
    f.feasible = true ∧ f.departure < f.original ∧
    f.withinWindow .symmetric (hours 9) = true ∧ f.withinWindow .forward (hours 9) = false ∧
    f.withinWindow .symmetric (hours 48) = true ∧ f.withinWindow .forward (hours 48) = false ∧
    onTime.withinWindow .symmetric (hours 9) = true ∧ onTime.withinWindow .forward (hours 9) = true ∧
    { f with decision := 590 }.withinWindow .symmetric (hours 9) = false ∧
    { f with readyAtGate := 590 }.withinWindow .symmetric (hours 9) = false ∧
    { f with seatAvailable := false }.withinWindow .symmetric (hours 9) = false := by decide

/-- Section 17(1)(a)(ii). Assume the large carrier cannot meet (i). The
decision comes two hours after the original time. A departure at hour 49
passes only under the alternative anchor. At hour 48 both anchors admit it.
EN and the French guide agree on the scheduled-departure rule throughout. -/
theorem issue_20_bilingual_s17_1_a_ii_missing_anchor :
    let offer : FlightOffer := {
      original := 0, decision := 120, readyAtGate := 2820, gateCloses := 2865,
      departure := 2940, seatAvailable := true }
    let at48 := { offer with departure := 2880 }
    offer.byCompetitorDeadline .scheduledDeparture = false ∧
    offer.byCompetitorDeadline .decisionTime = true ∧
    at48.byCompetitorDeadline .scheduledDeparture = true ∧
    at48.byCompetitorDeadline .decisionTime = true ∧
    { offer with decision := offer.original }.byCompetitorDeadline .decisionTime = false := by decide

/-- Section 27(2)(b). The same fare advertised with conference admission,
a concert ticket, an in-flight film or a themed flight. The last variation isolates the
effect of judging entertainment related to the flight yet non-incidental. -/
theorem issue_21_bilingual_s27_2_b_package_exemption :
    let conference := { torontoParisAd with activity := some {
      entertainment := false, incidentalToFlight := false, relatedToFlight := false } }
    let concert := { torontoParisAd with activity := some {
      entertainment := true, incidentalToFlight := false, relatedToFlight := false } }
    let film := { torontoParisAd with activity := some {
      entertainment := true, incidentalToFlight := true, relatedToFlight := true } }
    let themedFlight := { torontoParisAd with activity := some {
      entertainment := true, incidentalToFlight := false, relatedToFlight := true } }
    conference.covered .en = true ∧ conference.covered .fr = false ∧
    concert.covered .en = false ∧ concert.covered .fr = false ∧
    film.covered .en = true ∧ film.covered .fr = true ∧
    themedFlight.covered .en = false ∧ themedFlight.covered .fr = true := by decide

/-- Section 15(1) and (4). One seat short, passenger 1 would volunteer if
asked. The audit compares readings after selection. Asking everyone either
satisfies both readings or removes the need to select anyone. -/
theorem issue_22_bilingual_s15_1_all_vs_other_passengers :
    let partialCall : BoardingCall := {
      present := [1, 2, 3], seats := 2, asked := [2, 3], willing := [1] }
    let broadcast := { partialCall with asked := partialCall.present }
    let noTakers := { broadcast with willing := [] }
    partialCall.volunteers = [] ∧ partialCall.selected? = some 1 ∧
    partialCall.audit? = some (false, true) ∧
    broadcast.volunteers = [1] ∧ broadcast.selected? = none ∧ broadcast.audit? = none ∧
    noTakers.selected? = some 1 ∧ noTakers.audit? = some (true, true) := by decide

/-- Sections 12(2)(b), 14(1) and 14(3). A checked-in passenger receives
one hour's notice of a three-hour delay and starts waiting at the gate
75 minutes after the scheduled time. Both measures use the same assessment. -/
def delayedPassenger : WaitHistory where
  scheduled := 0
  notified := -60
  waitStarted := 75
  now := 135
  revised := 180
  category := .withinControl
  wouldDelayFurther := false

/-- Section 14(1). Whenever waiting begins by the original departure time,
the readings agree for every assessment time and all treatment conditions. -/
theorem issue_23_waiting_by_departure (h : WaitHistory) (early : h.waitStarted ≤ h.scheduled) :
    h.mealDue .personal = h.mealDue .elapsed := by
  simp [WaitHistory.mealDue, WaitHistory.minutes, Int.max_eq_left early]

/-- Section 14(1). Personal waiting and elapsed time can yield different
results. They coincide for a passenger waiting since scheduled departure.
The notice, control and further-delay checks remain in force. -/
theorem issue_23_bilingual_s14_1_waited_vs_elapsed :
    let h := delayedPassenger
    let presentAtDeparture := { h with waitStarted := h.scheduled }
    h.minutes .personal = 60 ∧ h.minutes .elapsed = 135 ∧
    h.mealDue .personal = false ∧ h.mealDue .elapsed = true ∧
    presentAtDeparture.mealDue .personal = true ∧ presentAtDeparture.mealDue .elapsed = true ∧
    { h with notified := -720 }.mealDue .elapsed = false ∧
    { h with category := .outsideControl }.mealDue .elapsed = false ∧
    { h with wouldDelayFurther := true }.mealDue .elapsed = false := by decide

end Appr.Issues
