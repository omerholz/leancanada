import Appr.Issues

/-!
# Comparing outcomes across sections

These results hold selected facts fixed so the effect of a single input can be
seen. Amount comparisons assume the relevant prerequisites have been met. All
amounts are APPR minima before more favourable terms, in whole Canadian dollars.
-/

namespace Appr.Interactions
open Appr.Issues

/-- Sections 11(4), 12(3), 14, 17 and 19. Four passengers with the same
12-hour late arrival. Vary only the safety classification and notice.
Both forms of care, the compensation gate and rebooking are separate outputs. -/
def cancellationDuties (category : ControlCategory) (notice : Minutes) :=
  let e := { cancellation notice with category := category }
  (entitledFoodAndCommDelayCancel e, entitledHotelDelayCancel e,
   section19Compensation e, resolveRebookingOrRefund e)

/-- Every combination of care and inconvenience compensation is attainable
even while the same rebooking branch applies. -/
theorem independentDuties :
    cancellationDuties .withinControl 719 =
      (true, true, .amount 1000, .anyCarrierSameAirportWithin48h) ∧
    cancellationDuties .withinControl 720 =
      (false, false, .amount 1000, .anyCarrierSameAirportWithin48h) ∧
    cancellationDuties .withinControlSafety 719 =
      (true, true, .notEligible, .anyCarrierSameAirportWithin48h) ∧
    cancellationDuties .withinControlSafety 720 =
      (false, false, .notEligible, .anyCarrierSameAirportWithin48h) := by decide

/-- Section 14(1)–(3). In the same cancellation an overnight stay is
expected even at the start of the wait. Food and communication come later. -/
theorem overnightBeforeMeals (w : Minutes) :
    let e := { cancellation 719 with waitAfterOrigDeparture := w }
    entitledHotelDelayCancel e = true ∧
      (entitledFoodAndCommDelayCancel e = true ↔ w ≥ 120) := by
  refine ⟨rfl, ?_⟩
  change (true && decide (w ≥ 120) && true) = true ↔ w ≥ 120
  simp

/-- Sections 19(1) and 20(1). Comparing the arrival tables for distinct
eligible events at a common positive delay. Nine quarters is sharp, attained
only in the first nonzero large-carrier delay tier. Both readings of s. 20(1)(a)
coincide on this domain. Zero monetary amounts are handled without division. -/
theorem boardingPremium (size : CarrierSize) (d : Int) (late : d > 0) :
    section20_1_amountStrictDelay d = section20_1_amount d ∧
    9 * section19_1_amount size d ≤ 4 * section20_1_amount d ∧
    (9 * section19_1_amount size d = 4 * section20_1_amount d ↔
      size = .large ∧ 180 ≤ d ∧ d < 360) := by
  refine ⟨?_, ?_⟩
  · simp [section20_1_amountStrictDelay, SignedMinutes, Int.not_le.mpr late]
  cases size <;>
    simp [section19_1_amount, section20_1_amount, hours, CAD, SignedMinutes] <;>
    by_cases h₁ : d < 180 <;> by_cases h₂ : d < 360 <;> by_cases h₃ : d < 540 <;>
    simp [h₁, h₂, h₃] <;> omega

/-- Sections 20(3)–(5). For the signed-offset reading, a one-minute increase
in the estimate used for prior payment or confirmation can increase the final
minimum by at most $900, holding actual arrival fixed. -/
theorem forecastSensitivity (estimate actual : Int) :
    let before := section20_5_adjustedAmount estimate actual
    let after := section20_5_adjustedAmount (estimate + 1) actual
    before ≤ after ∧ after ≤ before + 900 := by
  have floorAmount (e a : Int) :
      section20_5_adjustedAmount e a = section20_1_amount (max e a) := by
    unfold section20_5_adjustedAmount
    split
    · rename_i h
      rw [Int.max_eq_right (Int.le_of_lt h)]
    · rename_i h
      rw [Int.max_eq_left (Int.not_lt.mp h)]
  dsimp only
  rw [floorAmount, floorAmount]
  unfold section20_1_amount hours
  dsimp only [CAD, SignedMinutes]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Sections 20(3)–(5). Same five-hour actual delay, different prior amounts.
Without prior payment or written confirmation the actual tier is used. -/
theorem forecastSensitivityAttained :
    let e := deniedBoarding (.arrived 300)
    section20Compensation e = .amount 900 ∧
    section20Compensation e (priorExpected := some 359) = .amount 900 ∧
    section20Compensation e (priorExpected := some 360) = .amount 1800 := by decide

end Appr.Interactions
