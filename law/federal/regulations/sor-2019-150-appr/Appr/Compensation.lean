import Appr.Basic
import Appr.Classification
import Appr.Obligations

/-!
# Sections 19, 20, and 21 — Compensation for Inconvenience

Models:
- Section 12(2)(d), 12(3)(d), 12(4)(d): Eligibility gates for compensation
- Section 19(1): Minimum compensation for delay or cancellation (large vs. small carrier)
- Section 19(2): Minimum compensation when ticket is refunded under s. 17(2) ($400 / $125)
- Section 20(1)–(5): Minimum compensation for denial of boarding ($900 / $1,800 / $2,400),
  with explicit `Option` surfacing the missing refund case (`s. 17(2)` + `s. 20(1)`)
- Section 21: Cash vs. voucher / non-monetary compensation rules
-/

namespace Appr

/--
Section 12(2)(d) & 12(3)(d): Whether section 19 compensation applies.
- For `delay` (s. 12(2)(d)): within carrier's control, informed ≤ 14 days before original
  departure that arrival at original destination will be delayed (`notifiedArrivalDelayed = true`).
- For `cancellation` (s. 12(3)(d)): within carrier's control, informed ≤ 14 days before departure.
-/
def triggersSection19 (e : DisruptionEvent) (notifiedArrivalDelayed : Bool := true) : Bool :=
  match e.category, e.kind with
  | .withinControl, .delay =>
      (e.noticeBeforeDeparture ≤ days 14) && notifiedArrivalDelayed
  | .withinControl, .cancellation =>
      e.noticeBeforeDeparture ≤ days 14
  | _, _ => false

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

/--
Section 19(2): "Despite subsection (1), if paragraph 12(2)(d) or (3)(d) applies to a carrier
and the passenger's ticket is refunded in accordance with subsection 17(2), the carrier must
provide a minimum compensation of (a) $400, in the case of a large carrier; and (b) $125,
in the case of a small carrier."
-/
def section19_2_refundAmount (carrier : CarrierSize) : CAD :=
  match carrier with
  | .large => 400
  | .small => 125

/--
Full Section 19 compensation calculation.
Notice two structural consequences encoded directly from the text:
1. If refunded under s. 17(2), s. 19(2) ("Despite subsection (1)") overrides s. 19(1) to a flat
   $400 (large) / $125 (small), slashing compensation from $700/$1,000 (or $250/$500) even for
   severe 9h+ or multi-day disruptions!
2. If a flight has a 3h departure delay (unlocking s. 17(2) refund) and a 1h arrival delay
   (notified ≤ 14 days, triggering s. 12(2)(d)), taking a refund pays $400 under s. 19(2),
   whereas flying pays $0 under s. 19(1)!
-/
def section19Compensation (e : DisruptionEvent) (notifiedArrivalDelayed : Bool := true)
    (delayMinForS17 : Minutes := e.departureDelay) : CAD :=
  if !triggersSection19 e notifiedArrivalDelayed then
    0
  else
    let outcome := resolveSection17 e delayMinForS17
    if outcome == .refundUnusedPortion || outcome == .refundFullAndReturnFlight then
      section19_2_refundAmount e.carrier
    else
      match e.arrivalDelay with
      | some d => section19_1_amount e.carrier d
      | none   => 0

/--
Section 12(4)(d): Whether section 20 (denial of boarding compensation) applies.
No 14-day notice cutoff and no carrier-size distinction!
-/
def triggersSection20 (e : DisruptionEvent) : Bool :=
  e.category == .withinControl && e.kind == .denialOfBoarding

/--
Section 20(1): Minimum compensation for denial of boarding, when the passenger completes
alternate travel arrangements and arrives with `arrivalDelayMin`.
Notice:
- No distinction between large and small carriers!
- Ambiguous at `arrivalDelayMin ≤ 0` ("delayed by less than six hours" has no `> 0` lower bound).
  We provide both readings: `strictPositiveDelay` vs. `literalLessThanSixHours`.
-/
def section20_1_amount (arrivalDelayMin : SignedMinutes) : CAD :=
  if arrivalDelayMin < (hours 6 : Int) then
    900
  else if arrivalDelayMin < (hours 9 : Int) then
    1800
  else
    2400

def section20_1_amountStrictDelay (arrivalDelayMin : SignedMinutes) : CAD :=
  if arrivalDelayMin ≤ 0 then 0
  else section20_1_amount arrivalDelayMin

/--
Full Section 20 compensation evaluation returning `Option CAD`.
- Returns `some 0` if s. 12(4)(d) does not apply.
- Returns `some amt` if s. 12(4)(d) applies AND an arrival delay is defined.
- Returns `none` (STATUTORY GAP!) if s. 12(4)(d) applies AND the passenger takes a refund
  under s. 17(2) (`e.arrivalDelay = none`), because unlike s. 19(2), section 20 has NO
  refund compensation subsection!
-/
def section20Compensation (e : DisruptionEvent) : Option CAD :=
  if !triggersSection20 e then
    some 0
  else
    match e.arrivalDelay with
    | some d => some (section20_1_amount d)
    | none   => none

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
