import Appr.SourceData
import Appr.PassengerCases
import Appr.ContextCases
import Appr.BilingualCases

/-!
# Five baseline invariants and cases 1, 2, 5 and 9

All numbered cases are indexed in THEOREMS.md. These are properties of the
specified readings and supplied facts. See README.md for scope and evidence.
-/

namespace Appr.Issues

/-- **Positive Invariant 1 (`s. 22(2)`):** Every child strictly under age 14 matches
*exactly one* seat proximity tier (no age gaps, no overlapping tiers), and anyone
aged 14+ matches zero tiers. -/
theorem positive_s22_2_child_seating_exact_partition (age : Nat) :
    (age < 14 → (matchingS22Tiers age).length = 1) ∧
    (age ≥ 14 → matchingS22Tiers age = []) := by
  constructor
  · intro h
    unfold matchingS22Tiers matchesS22_2_a matchesS22_2_b matchesS22_2_c
    have hcases : age ≤ 4 ∨ (5 ≤ age ∧ age ≤ 11) ∨ age = 12 ∨ age = 13 := by omega
    rcases hcases with h1 | ⟨h2a, h2b⟩ | h3 | h4
    · simp [show age ≤ 4 from h1, show ¬(5 ≤ age) by omega, show ¬(age = 12) by omega,
        show ¬(age = 13) by omega]
    · simp [show ¬(age ≤ 4) by omega, h2a, h2b, show ¬(age = 12) by omega,
        show ¬(age = 13) by omega]
    · subst h3; decide
    · subst h4; decide
  · intro h
    unfold matchingS22Tiers matchesS22_2_a matchesS22_2_b matchesS22_2_c
    simp [show ¬(age ≤ 4) by omega, show ¬(age ≤ 11) by omega,
      show ¬(age = 12) by omega, show ¬(age = 13) by omega]

/-- **Positive Invariant 2 (`s. 19(1)`):** Without a refund override, delay/cancellation
compensation is monotonically non-decreasing in arrival delay. -/
theorem positive_s19_1_monotone_in_delay (c : CarrierSize) (d₁ d₂ : SignedMinutes)
    (h : d₁ ≤ d₂) :
    section19_1_amount c d₁ ≤ section19_1_amount c d₂ := by
  unfold section19_1_amount hours
  dsimp only [CAD, SignedMinutes] at *
  cases c <;> dsimp only
  · split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega
  · split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- **Positive Invariant 3 (`s. 19(1)`):** Whenever arrival delay reaches 3+ hours,
the s. 19(1) large-carrier tier exceeds the small-carrier tier. -/
theorem positive_s19_1_large_gt_small (d : SignedMinutes) (h : d ≥ (hours 3 : Int)) :
    section19_1_amount .small d < section19_1_amount .large d := by
  unfold section19_1_amount hours at *
  dsimp only [CAD, SignedMinutes] at *
  split
  · omega
  · split
    · omega
    · split <;> omega

/-- **Positive Invariant 4 (`s. 20(1)` & `s. 20(5)`):** Denied boarding compensation is
monotonically non-decreasing in arrival delay, and `s. 20(5)` adjustment is a one-way ratchet
never reducing the original modeled minimum. -/
theorem positive_s20_monotone_and_ratchet (expected actual : SignedMinutes) :
    section20_1_amount expected ≤ section20_5_adjustedAmount expected actual := by
  unfold section20_5_adjustedAmount
  dsimp only [CAD, SignedMinutes] at *
  split
  · unfold section20_1_amount hours
    dsimp only [CAD, SignedMinutes] at *
    split <;> split <;> (try split) <;> (try split) <;> omega
  · exact Nat.le_refl _

/-- **Positive Invariant 5 (`s. 1(4)`):** A small carrier operating on behalf of a large
carrier under a commercial agreement has large-carrier duties to that passenger. -/
theorem positive_s1_4_small_on_behalf_of_large :
    effectiveCarrierSize .small (some .large) = .large := rfl

/-- Lookup by exact provision label in the bilingual Schedule, ss. 32–33.
These are printed corporate and individual maxima, independent of judicial status. -/
def scheduledMaxima (provision : String) : Option (CAD × CAD) :=
  (schedule.find? (fun row => row.2.1 == provision)).map (·.2.2)

/-- Section 2 assigns no role by reference for s. 23. This observation alone
does not resolve responsibility for the obligation in s. 23(1). Case 15
separately considers the judicial status of s. 23(2). -/
theorem issue_01_section2_scope (onBehalf : Bool) :
    obligationSections.filter (fun s => (section2AssignedRoles s onBehalf).isEmpty) =
      [⟨23, 0⟩] ∧
    scheduledMaxima "23(1)" = some (25000, 5000) ∧
    scheduledMaxima "23(2)" = some (25000, 5000) := by
  cases onBehalf <;> decide

/-- Sections 1(4), 2(2), 12(3) and 19. A small operator has the large tier for
the passenger it carries for a large partner. The list of joint obligations
has different scope. The original carrier's own ticket supplies a control. -/
theorem issue_02_codeshare :
    let standalone := { cancellation 60 with carrier := effectiveCarrierSize .small none }
    let partner := { standalone with carrier := effectiveCarrierSize .small (some .large) }
    section19Compensation standalone = .amount 500 ∧
    section19Compensation partner = .amount 1000 ∧
    section2AssignedRoles ⟨18, 1⟩ true = [.operatingCarrier] ∧
    section2AssignedRoles ⟨18, 2⟩ true = [.operatingCarrier] ∧
    section2AssignedRoles ⟨19, 0⟩ true = [.operatingCarrier] ∧
    obligationSections.filter (fun s =>
      (section2AssignedRoles s true).contains .jointOperatingAndPartner) =
        [⟨7, 0⟩, ⟨22, 0⟩, ⟨24, 0⟩] := by
  decide

/-- Sections 3(3), 32–33 and Act s. 86.11(3). Absence of a designation for
3(3) is a schedule observation only. Eligibility elsewhere leaves this claim
intact, whereas prior payment for this same event blocks compensation. -/
theorem issue_05_other_regime :
    let e := cancellation 60
    schedule.length = 93 ∧ scheduledMaxima "3(3)" = none ∧
    scheduledMaxima "19(1)(a)(iii)" = some (25000, 5000) ∧
    scheduledMaxima "28(1)(f)" = some (5000, 1000) ∧
    section19Compensation e = .amount 1000 ∧
    section19Compensation { e with otherRegime := .eligible } = .amount 1000 ∧
    section19Compensation { e with otherRegime := .alreadyPaid } = .notEligible := by
  decide

/-- Sections 1(2), 1(4) and 19(1). Previous years are supplied in time order.
A single low year affects two successive windows even after traffic recovers.
The passenger-specific override neutralizes the effect for a qualifying partner. -/
theorem issue_09_rolling_window (a b low c d : Nat)
    (ha : 2000000 ≤ a) (hb : 2000000 ≤ b) (hl : low < 2000000)
    (hc : 2000000 ≤ c) (hd : 2000000 ≤ d) :
    let sizes := [classifyCarrierSize a b, classifyCarrierSize b low,
      classifyCarrierSize low c, classifyCarrierSize c d]
    sizes = [.large, .small, .small, .large] ∧
    sizes.map (fun s => section19_1_amount s 240) = [400, 125, 125, 400] ∧
    sizes.map (fun s => section19_1_amount (effectiveCarrierSize s (some .large)) 240) =
      [400, 400, 400, 400] := by
  simp [classifyCarrierSize, ha, hb, hc, hd, Nat.not_le.mpr hl]
  <;> decide

/-- Agency's January 2023 Sunwing illustration. Use threshold relations,
without inventing specific passenger counts for the two pandemic years. -/
theorem sunwingWindows (y18 y19 y20 y21 y22 : Nat)
    (h18 : 2000000 ≤ y18) (h19 : 2000000 ≤ y19) (h20 : y20 < 2000000)
    (h21 : y21 < 2000000) :
    classifyCarrierSize y18 y19 = .large ∧
    classifyCarrierSize y20 y21 = .small ∧ classifyCarrierSize y21 y22 = .small := by
  simp [classifyCarrierSize, h18, h19, Nat.not_le.mpr h20, Nat.not_le.mpr h21]

/-- Sections 19(1)–(2) and 20(1). Check all eleven amounts against the two
XML texts, independently of the hand-coded tiers. The test points check
the inclusive side of each threshold and the adjacent minute below it. -/
theorem printedCompensationAmounts :
    let delay := fun d => [CarrierSize.large, .small].flatMap fun size =>
      [180, 360, 540].map fun m => section19_1_amount size (m + d)
    delay 0 = delayTiers ∧
    delay (-1) = [0, 400, 700, 0, 125, 250] ∧
    [CarrierSize.large, .small].map section19_2_refundAmount = refundTiers ∧
    [1, 360, 540].map section20_1_amount = boardingTiers ∧
    [359, 539].map section20_1_amount = [900, 1800] := by decide

end Appr.Issues
