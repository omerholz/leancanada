import Appr.Obligations

/-!
# Selected compensation rules under ss. 12 and 19–21

The tables return minimum amounts in whole dollars. Separate evaluators check
the modeled eligibility facts and distinguish arrival evidence, ticket refunds
and provisional amounts. They do not establish that compensation was paid.
Section 19(3) filing timeliness is an input. Response timing under s. 19(4) and
payment and confirmation deadlines under s. 20(2), (4) are outside these checks.
-/

namespace Appr

/-- A resolved minimum can be zero. Missing facts and an open interpretation
are separate from that result and from failure of a prerequisite. -/
inductive Compensation where
  | amount (cad : CAD)
  | estimated (cad : CAD)
  | notEligible
  | refundPending
  | refundUnresolved
  | missingEvidence
  deriving Repr, DecidableEq, BEq

/-- Sections 12(2)(d) and 12(3)(d). A delay requires notice of delayed arrival. -/
def triggersSection19 (e : DisruptionEvent) : Bool :=
  e.category == .withinControl && e.noticeBeforeDeparture ≤ days 14 &&
    (e.kind == .cancellation || (e.kind == .delay && e.notifiedArrivalDelayed))

/--
Section 19(1): Minimum compensation for delay or cancellation based on actual arrival delay
at destination indicated on original ticket (in minutes).
-/
def section19_1_amount (carrier : CarrierSize) (arrivalDelayMin : SignedMinutes) : CAD :=
  if arrivalDelayMin < (hours 3 : Int) then
    0
  else if arrivalDelayMin < (hours 6 : Int) then
    match carrier with | .large => 400 | .small => 125
  else if arrivalDelayMin < (hours 9 : Int) then
    match carrier with | .large => 700 | .small => 250
  else
    match carrier with | .large => 1000 | .small => 500

/-- Section 19(2). Flat minimum when a qualifying s. 17(2) refund was made. -/
def section19_2_refundAmount (carrier : CarrierSize) : CAD :=
  match carrier with
  | .large => 400
  | .small => 125

/-- Sections 19(1)–(3), 17(2), 3(3). A requested refund alone cannot establish
receipt. A refund outside s. 17(2) supplies no arrival evidence for s. 19(1). -/
def section19Compensation (e : DisruptionEvent) (delayMinForS17 : Minutes := e.departureDelay) :
    Compensation :=
  if !triggersSection19 e || !e.timelyClaim || !canReceiveCompensation e.otherRegime then
    .notEligible
  else
    match e.outcome with
    | .arrived d => .amount (section19_1_amount e.carrier d)
    | .refunded =>
      if hasRefundRight e delayMinForS17 then .amount (section19_2_refundAmount e.carrier)
      else .missingEvidence
    | .refundRequested =>
      if hasRefundRight e delayMinForS17 then .refundPending else .missingEvidence
    | .pending _ | .missingEvidence => .missingEvidence

/-- Section 12(4)(d). -/
def triggersSection20 (e : DisruptionEvent) : Bool :=
  e.category == .withinControl && e.kind == .denialOfBoarding

/-- Section 20(1). One interpretation applies the first tier to every signed
offset less than six hours, including zero and negative offsets. -/
def section20_1_amount (arrivalDelayMin : SignedMinutes) : CAD :=
  if arrivalDelayMin < (hours 6 : Int) then
    900
  else if arrivalDelayMin < (hours 9 : Int) then
    1800
  else
    2400

/-- Section 20(1)(a). Alternative reading requiring a strictly positive delay. -/
def section20_1_amountStrictDelay (arrivalDelayMin : SignedMinutes) : CAD :=
  if arrivalDelayMin ≤ 0 then 0
  else section20_1_amount arrivalDelayMin

/--
Section 20(5): Adjustment after denied boarding compensation was paid/confirmed based on
expected arrival time.
Only adjusts if actual arrival is AFTER expected arrival (`actualDelay > expectedDelay`)
and the tier changes — a one-way ratchet with no downward clawback.
-/
def section20_5_adjustedAmount (expectedDelay actualDelay : SignedMinutes) : CAD :=
  let initial := section20_1_amount expectedDelay
  if actualDelay > expectedDelay then
    section20_1_amount actualDelay
  else
    initial

/-- Competing readings of the lower bound in s. 20(1)(a). -/
inductive ArrivalReading where
  | signedOffset
  | positiveDelay
  deriving Repr, DecidableEq

/-- Sections 20(1), (3), (5) and 3(3). For a completed trip, supply the prior
expected offset if payment or written confirmation was based on that estimate.
For a pending flight the estimate is the provisional basis for payment.
A s. 17(2) refund without arrival leaves this amount table unresolved. -/
def section20Compensation (e : DisruptionEvent) (reading : ArrivalReading := .signedOffset)
    (priorExpected : Option SignedMinutes := none) : Compensation :=
  if !triggersSection20 e || !canReceiveCompensation e.otherRegime then .notEligible
  else
    let tier := match reading with
      | .signedOffset => section20_1_amount
      | .positiveDelay => section20_1_amountStrictDelay
    match e.outcome with
    | .arrived d =>
      match priorExpected with
      | none => .amount (tier d)
      | some expected =>
        match reading with
        | .signedOffset => .amount (section20_5_adjustedAmount expected d)
        | .positiveDelay => .amount (tier (max expected d))
    | .pending d => .estimated (tier d)
    | .refunded => if hasRefundRight e then .refundUnresolved else .missingEvidence
    | .refundRequested => if hasRefundRight e then .refundPending else .missingEvidence
    | .missingEvidence => .missingEvidence

/--
Section 21: Conditions under which a carrier may substitute non-monetary compensation (e.g.,
a travel voucher) for mandatory monetary compensation.
-/
structure VoucherOffer where
  minMonetaryRequired : CAD
  voucherValue : CAD
  informedInWritingOfValue : Bool
  doesNotExpire : Bool
  passengerConfirmedInWriting : Bool
  deriving Repr, DecidableEq

def isValidSection21Voucher (v : VoucherOffer) : Bool :=
  (v.voucherValue > v.minMonetaryRequired) &&
  v.informedInWritingOfValue &&
  v.doesNotExpire &&
  v.passengerConfirmedInWriting

end Appr
