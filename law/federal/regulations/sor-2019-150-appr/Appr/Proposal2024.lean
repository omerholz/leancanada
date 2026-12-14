import Appr.PassengerCases

/-!
# December 2024 proposal, proposed s. 16 and selected s. 18 conditions

Source: [Canada Gazette, Part I, 21 December 2024, proposed ss. 14, 16, 18](https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-eng.html).

This comparison is a draft scenario, separate from the pinned regulation. The cases
assume a single-leg flight, so the next airport and final ticketed destination agree.
Assume the denial meets both definitions. The draft exception and the basis of a
refund are supplied independently of the pinned classification and refund test.
The timing and content of payment notices are outside this comparison.
-/

namespace Appr.Proposal2024

open Appr.Issues

/-- Proposed s. 16(2)(b)–(d) explicitly includes early and on-time arrivals. -/
def arrivalMinimum (delay : SignedMinutes) : CAD :=
  if delay < 360 then 900 else if delay < 540 then 1800 else 2400

/-- Proposed ss. 16(1)–(2), (4)–(5) and 18.
* `exceptional` means the full s. 18 test holds, including unavoidability despite
  reasonable measures. The pinned control category is not a substitute.
* `adjustedMinimum` is the greater of any amounts previously determined on the
  basis of expected arrival or confirmed in writing. Zero means neither applies.
* `refundUnder14` certifies the proposed s. 14(1), (2)(d) basis, such as a
  passenger declining unsuitable arrangements under proposed s. 13(9).
-/
def section16Compensation (e : DisruptionEvent) (exceptional : Bool)
    (adjustedMinimum : CAD := 0) (refundUnder14 : Bool := false) : Compensation :=
  if e.kind != .denialOfBoarding || exceptional || !canReceiveCompensation e.otherRegime then
    .notEligible
  else
    match e.outcome with
    | .arrived d => .amount (max adjustedMinimum (arrivalMinimum d))
    | .pending d => .estimated (max adjustedMinimum (arrivalMinimum d))
    | .refunded => if refundUnder14 then .amount (max adjustedMinimum 900) else .missingEvidence
    | .refundRequested => .refundPending
    | .missingEvidence => .missingEvidence

/-- Case 3. Assume the offer was declined for unmet travel needs and the ticket
was refunded under each instrument's respective rule. -/
theorem refundComparison :
    let e := deniedBoarding .refunded
    hasRefundRight e = true ∧
    section20Compensation e = .refundUnresolved ∧
    section16Compensation e false (refundUnder14 := true) = .amount 900 ∧
    section16Compensation e false = .missingEvidence ∧
    section16Compensation { e with outcome := .refundRequested } false = .refundPending ∧
    section16Compensation e true (refundUnder14 := true) = .notEligible := by
  decide

/-- Case 16. Check both readings of the pinned text on the same completed trips
used to evaluate the draft. -/
theorem earlyAndOnTimeComparison :
    let early := deniedBoarding (.arrived (-30))
    let onTime := deniedBoarding (.arrived 0)
    section20Compensation early .positiveDelay = .amount 0 ∧
    section20Compensation early .signedOffset = .amount 900 ∧
    section16Compensation early false = .amount 900 ∧
    section20Compensation onTime .positiveDelay = .amount 0 ∧
    section20Compensation onTime .signedOffset = .amount 900 ∧
    section16Compensation onTime false = .amount 900 := by
  decide

/-- For any arrival offset in this scenario the signed reading agrees with the
draft in the absence of an exception or a higher prior amount. -/
theorem signedReadingAgreement (d : SignedMinutes) :
    let e := deniedBoarding (.arrived d)
    section16Compensation e false = section20Compensation e .signedOffset := by
  change Compensation.amount (max 0 (arrivalMinimum d)) =
    Compensation.amount (section20_1_amount d)
  rw [Nat.zero_max]
  rfl

/-- Under the same assumptions the draft differs from the positive-delay
reading exactly for early and on-time arrivals. -/
theorem positiveReadingDifference (d : Int) :
    let e := deniedBoarding (.arrived d)
    (section16Compensation e false ≠ section20Compensation e .positiveDelay) ↔ d ≤ 0 := by
  dsimp only
  rw [signedReadingAgreement d]
  change (Compensation.amount (section20_1_amount d) ≠
    Compensation.amount (section20_1_amountStrictDelay d)) ↔ d ≤ 0
  by_cases h : d ≤ 0
  · have h6 : d < (hours 6 : Int) := by unfold hours; omega
    simp [section20_1_amountStrictDelay, section20_1_amount, h, h6]
  · simp [section20_1_amountStrictDelay, h]

/-- Proposed s. 16(2) and pinned s. 20(1). Both readings of the pinned text
and the proposal are tested immediately below, at and above each threshold. -/
theorem tierBoundaryControls :
    let agrees := fun (d : SignedMinutes) (amount : CAD) =>
      let e := deniedBoarding (.arrived d)
      section20Compensation e .positiveDelay = .amount amount ∧
      section20Compensation e .signedOffset = .amount amount ∧
      section16Compensation e false = .amount amount
    agrees 359 900 ∧ agrees 360 1800 ∧ agrees 361 1800 ∧
    agrees 539 1800 ∧ agrees 540 2400 ∧ agrees 541 2400 := by
  decide

/-- Proposed s. 16(1), (4)–(5) and pinned s. 20(3), (5). A prior seven-hour
estimate protects an existing higher amount. A later nine-hour arrival increases it.
The proposed s. 18 exception is a separate input. -/
theorem priorAmountControls :
    let trip := fun (d : SignedMinutes) => deniedBoarding (.arrived d)
    let prior := arrivalMinimum 420
    section16Compensation (deniedBoarding (.pending 420)) false = .estimated 1800 ∧
    section16Compensation (trip 0) false prior = .amount 1800 ∧
    section20Compensation (trip 0) .signedOffset (some 420) = .amount 1800 ∧
    section16Compensation (trip 540) false prior = .amount 2400 ∧
    section20Compensation (trip 540) .signedOffset (some 420) = .amount 2400 ∧
    section16Compensation (deniedBoarding .refunded) false prior true = .amount 1800 ∧
    section16Compensation (trip 540) true = .notEligible ∧
    section16Compensation (cancellation 0) false = .notEligible := by
  decide

/-- Proposed s. 18(a)(ii)(A)–(C), (b). Compare a later disruption with an
earlier delay or cancellation. Measure elapsed time between *scheduled*
departures. A substitute aircraft can qualify if the intended aircraft
was the same. The direct cause of the earlier flight is a separate fact. -/
structure KnockOn where
  priorKind : DisruptionKind
  directlyAttributable : Bool
  sameAircraftUsedOrIntended : Bool
  priorDirectlyCausedByListedSituation : Bool
  scheduledGap : Minutes
  unavoidableWithReasonableMeasures : Bool

/-- Only the secondary route to an exception. A separate direct exceptional
cause on the later flight would have to be tested under proposed s. 18(a)(i). -/
def secondaryException (size : CarrierSize) (k : KnockOn) : Bool :=
  k.priorKind != .denialOfBoarding && k.directlyAttributable &&
    k.sameAircraftUsedOrIntended && k.priorDirectlyCausedByListedSituation &&
    (size == .small || k.scheduledGap ≤ hours 24) && k.unavoidableWithReasonableMeasures

/-- Suppose the same aircraft is used and a listed weather event directly
caused the original delay. The later denial could not reasonably be avoided. -/
def weatherLink (gap : Minutes) : KnockOn := ⟨.delay, true, true, true, gap, true⟩

/-- Case 12. The two carrier sizes diverge exactly beyond a day, conditional
on the rest of the weather example. -/
theorem sizeDifference (gap : Minutes) :
    (secondaryException .large (weatherLink gap) ≠
      secondaryException .small (weatherLink gap)) ↔ gap > hours 24 := by
  change ((true && (false || decide (gap ≤ hours 24)) && true) ≠ true) ↔ gap > hours 24
  simp

/-- Proposed s. 18(a)(ii)(B). A flight affected *only* by an earlier knock-on
cannot act as a fresh directly affected starting point for this exception. -/
theorem noAutomaticRestart (k : KnockOn) (size : CarrierSize)
    (indirect : k.priorDirectlyCausedByListedSituation = false) :
    secondaryException size k = false := by
  simp [secondaryException, indirect]

/-- Case 12 with proposed ss. 16 and 18. Hold the actual arrival delay at
nine hours. Change only the scheduled separation from the original flight.
Assume no other exception, prior award or payment under another regime. -/
theorem scheduleBoundary :
    let e := { deniedBoarding (.arrived 540) with category := ControlCategory.outsideControl }
    let k := weatherLink 1440
    let later := weatherLink 1441
    let prior := some ControlCategory.outsideControl
    deemedCategory ⟨.delay, true, true⟩ prior = some e.category ∧
    section20Compensation e = .notEligible ∧
    section16Compensation e (secondaryException e.carrier k) = .notEligible ∧
    section16Compensation e (secondaryException e.carrier later) = .amount 2400 ∧
    section16Compensation { e with carrier := .small } (secondaryException .small later) =
      .notEligible ∧
    secondaryException .large { k with sameAircraftUsedOrIntended := false } = false ∧
    secondaryException .large { k with unavoidableWithReasonableMeasures := false } = false ∧
    secondaryException .large { k with priorKind := .denialOfBoarding } = false := by
  decide

end Appr.Proposal2024
