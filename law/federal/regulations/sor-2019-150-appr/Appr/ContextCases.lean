import Appr.Compensation
import Appr.Guidance
import Appr.SeatingAndBaggage
import Appr.Tarmac

/-!
# Cases 10–15 • Classification, disembarkation and baggage

These results distinguish consequences of the pinned APPR wording from
illustrative readings, agency examples, and the legal status of s. 23(2).
-/

namespace Appr.Issues

/-- Case 10, ss. 10(2), 11(2), 12(1). Without established mitigation the
current assessment controls, including when evidence is insufficient. An
ordinary within-control delay also passes through to the current assessment
even if the carrier did mitigate. -/
theorem issue_10_current_cause (prior : ControlCategory) (current : CurrentCause) :
    classifyLater ⟨.delay, true, false⟩ (some prior) current = current.category ∧
    classifyLater ⟨.delay, true, true⟩ (some .withinControl) current = current.category ∧
    classifyLater ⟨.delay, true, true⟩ (some .withinControl) (.within false) = some .withinControl ∧
    classifyLater ⟨.delay, true, false⟩ (some prior) .insufficientEvidence = none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Case 11, ss. 10(2) and 11(2). A prior denial of boarding cannot supply
either deeming rule. Qualifying delays or cancellations can. -/
theorem issue_11_prior_denial (prior : ControlCategory) (current : CurrentCause) :
    deemedCategory ⟨.denialOfBoarding, true, true⟩ (some prior) = none ∧
    classifyLater ⟨.denialOfBoarding, true, true⟩ (some prior) current = current.category ∧
    deemedCategory ⟨.delay, true, true⟩ (some .outsideControl) = some .outsideControl ∧
    deemedCategory ⟨.cancellation, true, true⟩ (some .withinControlSafety) =
      some .withinControlSafety := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Case 12, s. 10(2). Assuming recursive application, direct attribution and
reasonable mitigation at every link allow a weather classification to propagate.
Breaking either condition at the next link stops reliance on that earlier event.
The CTA guide, section 7, discusses duration and replacement options as evidence. -/
theorem issue_12_conditional_chain (n : Nat) :
    let prior := delayChain (some .outsideControl) n
    prior = some .outsideControl ∧
    classifyLater ⟨.delay, false, true⟩ prior (.within false) = some .withinControl ∧
    classifyLater ⟨.delay, true, false⟩ prior .insufficientEvidence = none := by
  refine ⟨?_, rfl, rfl⟩
  induction n with
  | zero => rfl
  | succ k ih => rw [delayChain, ih]; rfl

/-- Case 13, ss. 10–12 and 19(1). The two additive hypotheses disagree for
a tied four-hour delay. Duration alone does not break the tie in the benchmark. -/
theorem issue_13_tied_causes :
    let m : MultiCauseDelay := ⟨hours 2, hours 2⟩
    m.totalMinutes = hours 4 ∧
    section19_1_amount .large (multiCauseControlDelay_perCauseOnly m : Int) = 0 ∧
    section19_1_amount .large (multiCauseControlDelay_cumulative m : Int) = 400 ∧
    Guidance.schedulingAndSnow m = none := by
  decide

/-- Case 13, CTA guide section 7. Two hours of snow disruption and an hour
of scheduling error on one flight. The cumulative hypothesis would use the
three-hour tier even though the agency identifies snow as the primary cause. -/
theorem issue_13_scheduling_and_snow :
    let m : MultiCauseDelay := ⟨hours 2, hours 1⟩
    Guidance.schedulingAndSnow m = some .outsideControl ∧
    section19_1_amount .large (multiCauseControlDelay_perCauseOnly m : Int) = 0 ∧
    section19_1_amount .large (multiCauseControlDelay_cumulative m : Int) = 400 := by
  decide

/-- Case 13, CTA guide section 7. Despite four hours of weather delay, the
connection is made. The second flight's three-hour commercial delay alone
accounts for late arrival. Any transfer slack of at least an hour suffices. -/
theorem issue_13_connection_made (slack : Minutes) (h : hours 1 ≤ slack) :
    Guidance.weatherThenConsolidation (hours 4) (hours 3) slack =
      some (.withinControl, hours 3) := by
  unfold Guidance.weatherThenConsolidation hours at *
  dsimp [Minutes] at *
  split
  · rfl
  · omega

/-- Case 14, s. 9(1)(b), (2), (4). The aircraft is due to continue at minute
220. Only the passenger continuing on that aircraft expects a further flight.
At the final stop the readings disagree even though disembarkation is possible. -/
theorem issue_14_after_landing :
    let finalStop := { departureObservation 190 220 with
      phase := TarmacPhase.afterLanding false, earlierDisembarkationFeasible := true }
    let transit := { finalStop with phase := TarmacPhase.afterLanding true }
    finalStop.disembarkationPossible = true ∧
    mustOfferDisembarkation finalStop (scope := .aircraft) = false ∧
    mustOfferDisembarkation finalStop (scope := .passenger) = true ∧
    mustOfferDisembarkation transit (scope := .aircraft) = false ∧
    mustOfferDisembarkation transit (scope := .passenger) = false := by
  decide

/-- Case 14, s. 9(1)(a), (2), (4). At minute 215 the estimate for the same
flight slips from 220 to 230 minutes after door closure. The ongoing duty and
the point-in-time hypothesis diverge at the second observation. -/
theorem issue_14_revised_forecast :
    let first := departureObservation 180 220
    let later := { first with elapsedMinutes := 215, expectedTakeoff := some 230 }
    first.disembarkationPossible = true ∧ later.disembarkationPossible = true ∧
    mustOfferDisembarkation first = false ∧
    mustOfferDisembarkation first (atThreeHoursOnly := true) = false ∧
    mustOfferDisembarkation later = true ∧
    mustOfferDisembarkation later (atThreeHoursOnly := true) = false := by
  decide

/-- Case 14, s. 9(2) and section 4 of the CTA guide. At minute 180 with
continued treatment available, the strict and inclusive readings disagree
exactly at the forecast of 225 minutes. -/
theorem issue_14_takeoff_boundary (estimate : Minutes) :
    (offerAtThreeHours .strict estimate ≠ offerAtThreeHours .inclusive estimate) ↔
      estimate = 225 := by
  change Nat at estimate
  simp [offerAtThreeHours, departureObservation, mustOfferDisembarkation,
    imminentTakeoff, hours, Minutes]
  by_cases h : estimate = 225
  · subst estimate
    decide
  · by_cases below : estimate < 225
    · simp [h, below, Nat.le_of_lt below]
    · simp [h, below, show ¬estimate ≤ 225 by omega]

/-- Case 14, s. 9(2). The strict reading calls for an offer first at 225,
the inclusive reading first at 226 among these three future estimates.
Controls check the treatment and feasibility conditions separately. -/
theorem issue_14_forecast_examples :
    [224, 225, 226].map (offerAtThreeHours .strict) = [false, true, true] ∧
    [224, 225, 226].map (offerAtThreeHours .inclusive) = [false, false, true] ∧
    mustOfferDisembarkation
      { departureObservation 180 224 with canContinueSection8Treatment := false } = true ∧
    mustOfferDisembarkation
      { departureObservation 180 226 with disembarkationPossible := false } = false := by
  decide

/-- Case 15, s. 23(1)–(2). A bag returned damaged after ten days satisfies
both printed conditions. Excluding s. 23(2) under 2022 FCA 211 removes the
second APPR minimum. The separate minima alone cannot establish a double payment. -/
theorem issue_15_printed_baggage_conditions :
    let b : BaggageClaim := {
      baggageFeePaid := 50, carrierAdmitsLoss := false, lostDays := some 10
      isDamaged := true, lossOrDamageComp := 500, delayComp := 200 }
    section23_1_minComp b = some 550 ∧
    section23_2_minComp .printedText b = some 250 ∧
    section23_2_minComp .applyingFCA211 b = none := by
  decide

end Appr.Issues
