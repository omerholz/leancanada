import Appr.Basic
import Appr.Classification
import Appr.Tarmac
import Appr.Obligations
import Appr.Compensation
import Appr.SeatingAndBaggage
import Appr.Bilingual

/-!
# Formal Verification & Statutory Issue Proofs for SOR/2019-150 (APPR)

Every theorem in this file is machine-checked by Lean 4 with ZERO `sorry`s.

- **Part 1 — Positive Invariants:** Properties SOR/2019-150 satisfies cleanly.
- **Part 2 — Structural & Coverage Gaps:** Missing liability rules (`s. 2` vs `s. 23`),
  codeshare joint-liability mismatch (`s. 2(2)` vs `s. 1(4)`), denied-boarding refund gap (`s. 20`),
  outside-control denied-boarding omissions (`s. 10(3)(d)` / `s. 18(1.4)`), missing AMP (`s. 3(3)`).
- **Part 3 — Perverse Incentives, Non-Monotonicities & Threshold Cliffs:**
  Refund compensation slash (`s. 19(2)`), short-arrival-delay refund windfall (`s. 12(2)(c)–(d)` + `s. 19(2)`),
  12-hour treatment cliff (`s. 14`), two-year carrier-size cliff (`s. 1(2)`).
- **Part 4 — Causation, Temporal & Overlap Bugs:**
  Failed-mitigation gap (`s. 10(2)`), omitted earlier denied boarding (`s. 10(2)`/`11(2)`),
  unbounded knock-on recursion, multi-cause delay ambiguity, post-landing tarmac take-off anomaly (`s. 9(2)`),
  dual-trigger lost+damaged baggage overlap (`s. 23(1)`–`(2)`).
- **Part 5 — Bilingual English vs. French Legal Divergences:**
  Equally authoritative EN/FR texts proved legally unequal on `s. 18.1(2)`, `s. 28(1)(f)`,
  `s. 17(1)(a)(i)`/`s. 18(1)`, `s. 17(1)(a)(ii)`, `s. 27(2)(b)`, `s. 15(1)`, and `s. 14(1)`.
-/

namespace Appr.Issues

open Appr
open Appr.Bilingual

/-! ==========================================================================
    PART 1: POSITIVE INVARIANTS (PROPERTIES THE REGULATION GETS RIGHT)
    ========================================================================== -/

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
a large carrier always owes strictly more compensation than a small carrier. -/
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
never reducing the originally paid/confirmed amount. -/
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
carrier under a commercial agreement assumes full large-carrier status. -/
theorem positive_s1_4_small_on_behalf_of_large :
    effectiveCarrierSize .small (some .large) = .large := rfl


/-! ==========================================================================
    PART 2: STRUCTURAL & COVERAGE GAPS
    ========================================================================== -/

/-- **Issue 1 (`s. 2` vs `s. 23` — Missing Liability Assignment for Baggage):**
Every substantive carrier-obligation section in `5..24` is assigned a liable carrier
under `s. 2(1)–(3)` EXCEPT **section 23 (lost or damaged baggage)**, even though
`s. 4(1)` applies `ss. 2–24` to charter flights and Schedule Items 73–74 designate
`s. 23(1)` and `s. 23(2)` for $25,000 AMP penalties. -/
theorem issue_01_s2_omits_s23_baggage :
    (∀ s ∈ substantiveObligationSections, s ≠ 23 → section2AssignedRoles s false ≠ []) ∧
    section2AssignedRoles 23 false = [] ∧
    section2AssignedRoles 23 true = [] ∧
    scheduleMaxAmp .s23 = some (25000, 5000) := by
  decide

/-- **Issue 2 (`s. 2(2)` vs `s. 1(4)` — Codeshare Joint-Liability Asymmetry):**
Under a commercial agreement (codeshare), `s. 1(4)` upgrades the small operating carrier
to large-carrier obligations for all sections, yet `s. 2(2)` makes the large contracting
carrier jointly liable ONLY for airport notices (`s. 7`), child seating (`s. 22`), and
musical instruments (`s. 24`) — NOT for tarmac delays (`ss. 8–9`), disruption obligations
(`ss. 10–18.2`), or cash compensation (`ss. 19–21`). -/
theorem issue_02_codeshare_no_joint_liability_for_disruptions :
    effectiveCarrierSize .small (some .large) = .large ∧
    (.jointOperatingAndPartner ∈ section2AssignedRoles 24 true) ∧
    (∀ s ∈ [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21],
      .jointOperatingAndPartner ∉ section2AssignedRoles s true) := by
  refine ⟨rfl, ?_, ?_⟩
  · simp [section2AssignedRoles, issuingCarrierLiable, operatingCarrierLiable, jointCommercialLiability]
  · intro s hs
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [section2AssignedRoles, issuingCarrierLiable, operatingCarrierLiable, jointCommercialLiability]

/-- **Issue 3 (`s. 12(4)(c)–(d)` + `s. 17(2)` + `s. 20(1)` — Denied-Boarding Refund Gap):**
Unlike `s. 19(2)` (which explicitly sets compensation when a delayed/cancelled ticket is
refunded under `s. 17(2)`), **section 20 contains NO refund subsection**.
When a passenger is denied boarding within carrier control and exercises their statutory
right to a refund under `s. 17(2)`, no flight ever arrives (`arrivalDelay = none`),
leaving `s. 20(1)` compensation formally undefined (`none`). -/
theorem issue_03_s20_denied_boarding_refund_gap :
    ∃ e : DisruptionEvent,
      triggersSection17 e = true ∧
      resolveSection17 e = .refundUnusedPortion ∧
      triggersSection20 e = true ∧
      section20Compensation e = none := by
  refine ⟨{
    carrier := .large
    category := .withinControl
    kind := .denialOfBoarding
    noticeBeforeDeparture := 0
    departureDelay := 0
    arrivalDelay := none
    passengerDesiresAlternate := true
    waitAfterOrigDeparture := 0
    expectsOvernightWait := false
    treatmentWouldDelayFurther := false
    canRebookOwnWithin9h := false
    canRebookAnyWithin48h := false
    canRebookOwnWithin48h := false
    alternatesAccommodateNeeds := false
    passengerChoosesRefund := true
    strandedMidTripPointless := false
  }, ?_, ?_, ?_, ?_⟩ <;> decide

/-- **Issue 4 (`s. 10(3)(d)` + `s. 15` + `s. 16` + `s. 18(1.4)` — Outside-Control Denied-Boarding Hole):**
The 2022 refund amendment (`SOR/2022-134`) granted refunds when outside-control delays or
cancellations cannot be rebooked within 48h (`s. 18(1.1)`), but omitted **outside-control
denial of boarding (`s. 10(3)(d)` + `s. 18(1.4)`)**!
Moreover, `s. 10(3)(d)` does not trigger `s. 15(1)` (asking for volunteers) or `s. 16` (food/hotel).
Result: Two identical passengers stranded >48h by the exact same outside-control event —
one via cancellation gets a mandatory refund, while one via denied boarding gets NO refund,
NO volunteer request, and NO treatment. -/
theorem issue_04_outside_control_denied_boarding_no_refund_volunteers_treatment :
    ∃ eCancel eDenied : DisruptionEvent,
      eCancel.category = .outsideControl ∧
      eDenied.category = .outsideControl ∧
      eCancel.canRebookOwnWithin48h = false ∧
      eDenied.canRebookOwnWithin48h = false ∧
      hasRefundRight eCancel = true ∧
      hasRefundRight eDenied = false ∧
      mustAskForVolunteers eDenied = false ∧
      entitledAnyTreatment eDenied = false := by
  let base : DisruptionEvent := {
    carrier := .large
    category := .outsideControl
    kind := .cancellation
    noticeBeforeDeparture := 60
    departureDelay := 0
    arrivalDelay := none
    passengerDesiresAlternate := true
    waitAfterOrigDeparture := hours 50
    expectsOvernightWait := true
    treatmentWouldDelayFurther := false
    canRebookOwnWithin9h := false
    canRebookAnyWithin48h := false
    canRebookOwnWithin48h := false
    alternatesAccommodateNeeds := false
    passengerChoosesRefund := true
    strandedMidTripPointless := true
  }
  refine ⟨base, { base with kind := .denialOfBoarding }, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- **Issue 5 (`s. 3(3)` vs Schedule — Unenforceable Prohibition on Multi-Regime Refusal):**
Section 3(3) explicitly prohibits carriers from refusing APPR compensation because a passenger
is also eligible under another passenger rights regime (e.g., EU261), yet `s. 3(3)` is NOT
designated in the Schedule — carrying zero AMP penalty. -/
theorem issue_05_s3_3_omitted_from_amp_schedule :
    scheduleMaxAmp .s3_3 = none := rfl


/-! ==========================================================================
    PART 3: PERVERSE INCENTIVES, NON-MONOTONICITIES & THRESHOLD CLIFFS
    ========================================================================== -/

/-- **Issue 6 (`s. 19(1)` vs `s. 19(2)` — Refund Slashes Compensation by up to 60% / 75%):**
Formal counterexample to severity-monotonicity:
A passenger whose flight is cancelled within carrier control and faces a 12-hour delay:
- If they accept the horrible rebooking (12h late) → **$1,000** (large) / **$500** (small).
- If the disruption ruins their trip so they take a refund (`s. 17(2)`) → **$400** (large) / **$125** (small).
A carrier financially saves **$600** (large) or **$375** (small) per passenger if its alternate
arrangements are unusable enough to push passengers into requesting a refund! -/
theorem issue_06_s19_2_refund_slashes_compensation :
    ∃ (eFlyLarge eRefLarge eFlySmall eRefSmall : DisruptionEvent),
      section19Compensation eFlyLarge = 1000 ∧
      section19Compensation eRefLarge = 400 ∧
      section19Compensation eRefLarge < section19Compensation eFlyLarge ∧
      section19Compensation eFlySmall = 500 ∧
      section19Compensation eRefSmall = 125 ∧
      section19Compensation eRefSmall < section19Compensation eFlySmall := by
  let mk (c : CarrierSize) (refund : Bool) : DisruptionEvent := {
    carrier := c
    category := .withinControl
    kind := .cancellation
    noticeBeforeDeparture := hours 2
    departureDelay := 0
    arrivalDelay := if refund then none else some (hours 12 : Int)
    passengerDesiresAlternate := true
    waitAfterOrigDeparture := hours 12
    expectsOvernightWait := true
    treatmentWouldDelayFurther := false
    canRebookOwnWithin9h := false
    canRebookAnyWithin48h := true
    canRebookOwnWithin48h := true
    alternatesAccommodateNeeds := !refund
    passengerChoosesRefund := refund
    strandedMidTripPointless := false
  }
  refine ⟨mk .large false, mk .large true, mk .small false, mk .small true,
    ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- **Issue 7 (`s. 12(2)(c)–(d)` + `s. 17(2)` + `s. 19(2)` — Short-Arrival-Delay Refund Windfall):**
Because `s. 12(2)(c)` says "a delay of three hours or more" without specifying *arrival* vs.
*departure* delay, and `s. 12(2)(d)` triggers on *any* arrival delay notified ≤ 14 days:
A passenger with a **3h departure delay** (triggering `s. 17(2)`) whose flight arrives only
**1h late** gets **$0** if they fly (`s. 19(1)`), but **$400** if they decline rebooking and
take a refund (`s. 19(2)` overrides `s. 19(1)` with "Despite subsection (1)")! -/
theorem issue_07_s19_2_short_arrival_delay_refund_windfall :
    ∃ (eFly eRefund : DisruptionEvent),
      eFly.departureDelay = hours 3 ∧
      eFly.arrivalDelay = some (hours 1 : Int) ∧
      eRefund.departureDelay = hours 3 ∧
      eRefund.arrivalDelay = some (hours 1 : Int) ∧
      section19Compensation eFly = 0 ∧
      section19Compensation eRefund = 400 := by
  let eFly : DisruptionEvent := {
    carrier := .large
    category := .withinControl
    kind := .delay
    noticeBeforeDeparture := hours 4
    departureDelay := hours 3
    arrivalDelay := some (hours 1 : Int)
    passengerDesiresAlternate := true
    waitAfterOrigDeparture := hours 3
    expectsOvernightWait := false
    treatmentWouldDelayFurther := false
    canRebookOwnWithin9h := true
    canRebookAnyWithin48h := true
    canRebookOwnWithin48h := true
    alternatesAccommodateNeeds := true
    passengerChoosesRefund := false
    strandedMidTripPointless := false
  }
  let eRefund : DisruptionEvent := {
    eFly with
    alternatesAccommodateNeeds := false
    passengerChoosesRefund := true
  }
  refine ⟨eFly, eRefund, rfl, rfl, rfl, rfl, ?_, ?_⟩ <;> decide

/-- **Issue 8 (`s. 11(4)(b)` / `s. 12(3)(b)` + `s. 14` — The 12-Hour Notice Cliff):**
A 1-minute difference in cancellation notice (`719 min` vs `720 min` before departure) drops
a stranded passenger's entitlement from full meals + communication + overnight hotel to **zero**,
even when stranded away from home on a multi-day cancellation. -/
theorem issue_08_s14_twelve_hour_cliff :
    ∃ (e11h59 e12h00 : DisruptionEvent),
      e11h59.noticeBeforeDeparture + 1 = e12h00.noticeBeforeDeparture ∧
      e11h59.expectsOvernightWait = true ∧
      e12h00.expectsOvernightWait = true ∧
      entitledFoodAndCommDelayCancel e11h59 = true ∧
      entitledHotelDelayCancel e11h59 = true ∧
      entitledFoodAndCommDelayCancel e12h00 = false ∧
      entitledHotelDelayCancel e12h00 = false := by
  let base : DisruptionEvent := {
    carrier := .large
    category := .withinControl
    kind := .cancellation
    noticeBeforeDeparture := hours 12 - 1 -- 719 minutes
    departureDelay := 0
    arrivalDelay := some (hours 24 : Int)
    passengerDesiresAlternate := true
    waitAfterOrigDeparture := hours 24
    expectsOvernightWait := true
    treatmentWouldDelayFurther := false
    canRebookOwnWithin9h := false
    canRebookAnyWithin48h := true
    canRebookOwnWithin48h := true
    alternatesAccommodateNeeds := true
    passengerChoosesRefund := false
    strandedMidTripPointless := false
  }
  refine ⟨base, { base with noticeBeforeDeparture := hours 12 },
    by decide, rfl, rfl, by decide, by decide, by decide, by decide⟩

/-- **Issue 9 (`s. 1(2)` — Two-Year "Large Carrier" Conjunctive Cliff):**
Because `s. 1(2)` requires ≥ 2,000,000 worldwide passengers during *each* of the two
preceding calendar years, a single shock year (e.g., pandemic dip to 1.99M) downgrades a
50M-passenger airline to `small` carrier status for the next two years, cutting minimum
3–6h delay compensation by 68.75% (`$400 → $125`). -/
theorem issue_09_s1_2_carrier_size_shock_downgrade :
    classifyCarrierSize 50_000_000 1_999_999 = .small ∧
    section19_1_amount (classifyCarrierSize 50_000_000 50_000_000) (hours 4 : Int) = 400 ∧
    section19_1_amount (classifyCarrierSize 50_000_000 1_999_999) (hours 4 : Int) = 125 := by
  decide


/-! ==========================================================================
    PART 4: CAUSATION, TEMPORAL & OVERLAP BUGS
    ========================================================================== -/

/-- **Issue 10 (`s. 10(2)` & `s. 11(2)` vs `s. 12(1)` — Failed-Mitigation Classification Gap):**
When a flight disruption is directly attributable to an earlier outside-control delay (or
safety delay), and the carrier **fails** to take all reasonable mitigation measures
(`mitigated = false`), neither `s. 10(2)` nor `s. 11(2)` applies — yet the regulation
contains NO explicit deeming clause placing unmitigated knock-ons into `s. 12(1)`!
Under literal reading, `classifyLiteral` returns `none` (unclassified). -/
theorem issue_10_failed_mitigation_classification_gap :
    classifyLiteral (.knockOn .delay .directOutside false) = none ∧
    classifyLiteral (.knockOn .delay .directWithinControlSafety false) = none := by
  decide

/-- **Issue 11 (`s. 10(2)` & `s. 11(2)` — Earlier *Denial of Boarding* Omitted from Knock-On Rule):**
Both `s. 10(2)` and `s. 11(2)` explicitly cover a disruption directly attributable to an
earlier *delay or cancellation*, omitting an earlier *denial of boarding* (even when the
carrier took all reasonable mitigation measures!). -/
theorem issue_11_knock_on_omits_earlier_denied_boarding :
    classifyLiteral (.knockOn .delay .directOutside true) = some .outsideControl ∧
    classifyLiteral (.knockOn .cancellation .directOutside true) = some .outsideControl ∧
    classifyLiteral (.knockOn .denialOfBoarding .directOutside true) = none ∧
    classifyLiteral (.knockOn .denialOfBoarding .directWithinControlSafety true) = none := by
  decide

/-- **Issue 12 (`s. 10(2)` — Unbounded Recursive Knock-On Chain):**
Nothing in `s. 10(2)` bounds the number of consecutive flights over which an earlier
outside-control event propagates: for ANY chain length `n : Nat` (e.g., 100 flights later),
inductive application of `s. 10(2)` keeps classifying the disruption as `outsideControl`. -/
theorem issue_12_unbounded_knock_on_recursion (n : Nat) :
    appliesSection10Literal (weatherKnockOnChain n) = true := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp [weatherKnockOnChain, appliesSection10Literal, ih]

/-- **Issue 13 (`ss. 10–12` — Simultaneous Multi-Cause Attribution Ambiguity):**
When a 4-hour arrival delay is composed of 2h outside control + 2h within carrier control,
neither individual cause reaches the 3-hour threshold (`180 min`), yet the combined delay is
4 hours (`240 min`). Because `ss. 10–12` have no multi-cause allocation rule (and `ss. 11(1)`,
`12(1)` are only "Subject to subsection 10(2)", not `s. 10(1)`), two natural readings yield
completely different compensation: `$0` vs. `$400`. -/
theorem issue_13_multi_cause_delay_ambiguity :
    ∃ m : MultiCauseDelay,
      m.totalMinutes = hours 4 ∧
      section19_1_amount .large (multiCauseControlDelay_perCauseOnly m : Int) = 0 ∧
      section19_1_amount .large (multiCauseControlDelay_cumulative m : Int) = 400 := by
  refine ⟨{ outsideControlMinutes := hours 2, safetyMinutes := 0, withinControlMinutes := hours 2 },
    ?_, ?_, ?_⟩ <;> decide

/-- **Issue 14 (`s. 9(1)(b)` + `s. 9(2)` — Post-Landing Take-Off Exception & 3h->3h45 Slip):**
1. Literal `s. 9(2)` excuses disembarkation at 3h10 **after landing** at the passenger's
   *final destination* if the aircraft is likely to take off again (e.g., on its next leg)
   within 3h45!
2. If take-off is initially estimated `< 3h45` at `t = 180 min` (excusing disembarkation),
   and then slips past `3h45` at `t = 215 min`, a literal point-in-time reading of
   `s. 9(1)(a)` ("three hours after...") is false at BOTH timestamps! -/
theorem issue_14_s9_2_tarmac_anomalies :
    (∃ s : TarmacState,
      s.atCanadianAirport = true ∧
      s.phase = .afterLanding ∧
      s.atPassengersFinalDestination = true ∧
      s.elapsedMinutes = 190 ∧
      mustAllowDisembarkationLiteral s = false) ∧
    (∃ s180 s215 : TarmacState,
      s180.elapsedMinutes = hours 3 ∧
      s215.elapsedMinutes = 215 ∧
      s180.likelyTakeOffBefore3h45 = true ∧
      s215.likelyTakeOffBefore3h45 = false ∧
      pointInTimeReading_s9_1_a s180 = false ∧
      pointInTimeReading_s9_1_a s215 = false) := by
  constructor
  · refine ⟨{
      atCanadianAirport := true
      phase := .afterLanding
      elapsedMinutes := 190
      likelyTakeOffBefore3h45 := true
      atPassengersFinalDestination := true
      canContinueSection8Treatment := true
      disembarkationPossible := true
      earlierDisembarkationFeasible := true
    }, rfl, rfl, rfl, rfl, by decide⟩
  · let s180 : TarmacState := {
      atCanadianAirport := true
      phase := .beforeTakeOff
      elapsedMinutes := hours 3
      likelyTakeOffBefore3h45 := true
      atPassengersFinalDestination := false
      canContinueSection8Treatment := true
      disembarkationPossible := true
      earlierDisembarkationFeasible := false
    }
    let s215 : TarmacState := {
      s180 with
      elapsedMinutes := 215
      likelyTakeOffBefore3h45 := false
    }
    refine ⟨s180, s215, rfl, rfl, rfl, rfl, by decide, by decide⟩

/-- **Issue 15 (`s. 23(1)` & `s. 23(2)` — Dual-Trigger Overlap for Lost + Damaged Baggage):**
When checked baggage is lost for 10 days (`≤ 21 days`) AND arrives damaged, BOTH `s. 23(1)`
and `s. 23(2)` independently trigger with no mutual-exclusion rule — requiring baggage fee
reimbursement under both subsections simultaneously. -/
theorem issue_15_s23_dual_trigger_lost_and_damaged :
    ∃ b : BaggageClaim,
      triggersSection23_1 b = true ∧
      triggersSection23_2 b = true ∧
      section23_1_minComp b > 0 ∧
      section23_2_minComp b > 0 := by
  refine ⟨{
    baggageFeePaid := 50
    carrierAdmitsLoss := false
    isLost := true
    lostDays := 10
    isDamaged := true
    montrealLossOrDamageComp := 500
    montrealDelayComp := 200
  }, by decide, by decide, by decide, by decide⟩

/-- **Issue 16 (`s. 20(1)(a)` — Denied Boarding Ambiguity for On-Time / Early Rebooked Arrival):**
`s. 20(1)(a)` sets $900 "if the arrival ... is delayed by less than six hours" with no
`> 0` lower bound. If a denied-boarding passenger is rebooked onto an earlier/faster flight
arriving 15 minutes early (`-15 min`), the literal `< 6h` reading pays **$900** while the
strict "must be delayed (`> 0`)" reading pays **$0**. -/
theorem issue_16_s20_1_a_early_arrival_ambiguity :
    section20_1_amount (-15) = 900 ∧
    section20_1_amountStrictDelay (-15) = 0 := by
  decide


/-! ==========================================================================
    PART 5: BILINGUAL ENGLISH vs. FRENCH LEGAL DIVERGENCES
    (Equally Authoritative Texts — Constitution Act, 1867 s. 133; OLA s. 13)
    ========================================================================== -/

/-- **Issue 17 (Bilingual Divergence — `s. 18.1(2)` Lower Class of Service Refund):**
- **EN:** refund *"the **difference in the cost** of the applicable portion"* (`orig - lower`)
- **FR:** *"rembourse **la portion applicable du titre de transport**"* (`orig` — omits price difference!)
For EVERY downgrade where the lower-class portion has positive price (`lower > 0`, `lower ≤ orig`),
English and French mandate **strictly different refund amounts**! -/
theorem issue_17_bilingual_s18_1_2_lower_class_refund
    (origPrice lowerPrice : CAD) (hPos : lowerPrice > 0) (hLe : lowerPrice ≤ origPrice) :
    s18_1_2_refund_EN origPrice lowerPrice < s18_1_2_refund_FR origPrice lowerPrice := by
  unfold s18_1_2_refund_EN s18_1_2_refund_FR
  dsimp only [CAD] at *
  omega

/-- Concrete illustration of Issue 17: $1,200 business ticket downgraded to $400 economy
yields an $800 refund in English vs. a $1,200 refund in French! -/
theorem issue_17_example :
    s18_1_2_refund_EN 1200 400 = 800 ∧ s18_1_2_refund_FR 1200 400 = 1200 := by
  decide

/-- **Issue 18 (Bilingual Divergence — `s. 28(1)(f)` Advertising of Uncollected Taxes):**
- **EN:** must disclose published uncollected taxes paid *"at the point of **origin or departure**"*
- **FR:** must disclose those paid *"au point de **départ ou d'arrivée**"* (departure or **ARRIVAL**!)
For any mandatory published arrival tax at destination, French requires disclosure (up to $5,000
AMP under Schedule Item 84) while English does not! -/
theorem issue_18_bilingual_s28_1_f_arrival_tax_divergence :
    s28_1_f_mustDisclose_EN .arrival = false ∧
    s28_1_f_mustDisclose_FR .arrival = true := by
  decide

/-- **Issue 19 (Bilingual Divergence — `s. 17(1)(a)(i)` & `s. 18(1)` "within Xh of" vs "suivant"):**
- **EN:** *"departs **within nine hours / 48 hours of** the departure time"* (symmetric: allows earlier flight)
- **FR:** *"dont le départ a lieu **dans les neuf / quarante-huit heures suivant** l'heure de départ"*
  (strictly **following** original departure!)
Whenever an airline rebooks a passenger onto a flight departing earlier (e.g., 2h earlier),
English deems the window satisfied while French deems it violated! -/
theorem issue_19_bilingual_rebooking_earlier_flight
    (origDep : Timestamp) (earlierBy : Minutes) (windowMin : Minutes)
    (hEarlier : 0 < earlierBy) (hWithin : earlierBy ≤ windowMin) :
    rebookWindowSatisfied_EN origDep (origDep - (earlierBy : Int)) windowMin = true ∧
    rebookWindowSatisfied_FR origDep (origDep - (earlierBy : Int)) windowMin = false := by
  dsimp [Timestamp, Minutes] at origDep earlierBy windowMin hEarlier hWithin
  unfold rebookWindowSatisfied_EN rebookWindowSatisfied_FR
  constructor
  · have hsub : origDep - (earlierBy : Int) - origDep = -(earlierBy : Int) := by omega
    rw [hsub]
    simp [Int.natAbs_neg, hWithin]
  · simp [show ¬(origDep ≤ origDep - (earlierBy : Int)) by omega]

/-- **Issue 20 (Bilingual Divergence — `s. 17(1)(a)(ii)` Missing Anchor Time in French):**
- **EN:** *"within 48 hours **of the departure time that is indicated on that original ticket**"*
- **FR:** *"dans les quarante-huit heure"* [sic] — omits the anchor timestamp completely.
Whenever the rebooking decision / notice occurs at `anchor ≠ origDep`, the French deadline
anchored to decision time diverges from the English deadline anchored to original departure! -/
theorem issue_20_bilingual_s17_1_a_ii_missing_anchor
    (origDep anchor : Timestamp) (hNe : anchor ≠ origDep) :
    s17_1_a_ii_deadline_EN origDep ≠ s17_1_a_ii_deadline_FR_anchoredTo anchor := by
  unfold s17_1_a_ii_deadline_EN s17_1_a_ii_deadline_FR_anchoredTo hours
  dsimp only [Timestamp] at *
  omega

/-- **Issue 21 (Bilingual Divergence — `s. 27(2)(b)` Advertising Package Exemption):**
- **EN:** exempts packages bundling airfare with an *"entertainment activity"*
- **FR:** exempts packages bundling airfare with *"autre activité"* (ANY non-incidental activity!)
A medical/conference/educational travel package is regulated in English but exempt in French! -/
theorem issue_21_bilingual_s27_2_b_package_exemption :
    s27_2_b_exempt_EN .medicalOrEducationalOrConferenceActivity true = false ∧
    s27_2_b_exempt_FR .medicalOrEducationalOrConferenceActivity true = true := by
  decide

/-- **Issue 22 (Bilingual Divergence — `s. 15(1)` Volunteer Request: "all" vs "aux autres"):**
- **EN:** carrier must ask *"all passengers"* for volunteers before denying boarding.
- **FR:** carrier must ask *"aux autres passagers"* (*the other* passengers, excluding the denied one).
If the carrier asks passengers `[2, 3]` but never asks passenger `1` (whom it then denies),
French is satisfied while English is violated! -/
theorem issue_22_bilingual_s15_1_all_vs_other_passengers :
    let passengers := [1, 2, 3]
    let asked := fun p => p != 1
    s15_1_satisfied_EN passengers asked 1 = false ∧
    s15_1_satisfied_FR passengers asked 1 = true := by
  decide

/-- **Issue 23 (Bilingual Divergence — `s. 14(1)` Active Waiting vs. Elapsed Clock Time):**
- **EN:** requires that *"a passenger has waited two hours after the departure time"*.
- **FR:** requires only that *"il s'est écoulé deux heures depuis l'heure de départ"* (2h elapsed).
If a flight is delayed 3h and a passenger checks in late (having personally waited only 1h after
the original departure time, while 2h15 have elapsed on the clock), French grants meals while
literal English does not. -/
theorem issue_23_bilingual_s14_1_waited_vs_elapsed :
    s14_1_waitMet_EN (hours 1) = false ∧
    s14_1_waitMet_FR (hours 2 + 15) = true := by
  decide

end Appr.Issues
