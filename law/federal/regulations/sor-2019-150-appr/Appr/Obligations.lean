import Appr.Basic
import Appr.Classification

/-!
# Selected passenger duties under ss. 10–18.2

The disruption and the applicable carrier size are supplied as facts. Decisions about
feasible routes, reasonable service, and travel needs are inputs. A tariff may give
additional rights (s. 2). These checks cover selected triggers, deadlines and ordering
rules only. Communication content and accessibility, the mechanics of providing service,
and an audit of the carrier's actual performance are outside this model.
-/

namespace Appr

/-- One passenger's status at the ticketed destination. A refund and an actual arrival
cannot be recorded together. A refund relates to the ticket, not to ancillary charges.
Signed offsets use the original scheduled arrival. -/
inductive TripOutcome where
  | arrived (delay : SignedMinutes)
  | pending (expected : SignedMinutes)
  | missingEvidence
  | refundRequested
  | refunded
  deriving Repr, DecidableEq, BEq

/-- Election includes a completed refund. Receipt is tested separately in s. 19(2). -/
def TripOutcome.electedRefund : TripOutcome → Bool
  | .refundRequested | .refunded => true
  | _ => false

/-- Section 1(4) may change the carrier size for this passenger. Use the effective size.
The offer and confirmation fields describe the facts at the point of decision. -/
structure DisruptionEvent where
  carrier : CarrierSize
  category : ControlCategory
  kind : DisruptionKind
  /-- Minutes before scheduled departure. Notice at or after departure is recorded as zero. -/
  noticeBeforeDeparture : Minutes
  departureDelay : Minutes
  outcome : TripOutcome
  /-- Desire for alternate arrangements or a refund for a delay of at least three hours. -/
  passengerDesiresAlternate : Bool
  /-- Personal wait after original departure under the chosen s. 14(1) reading. -/
  waitAfterOrigDeparture : Minutes
  expectsOvernightWait : Bool
  /-- Sections 14(3), 16(3). Examples apply the same assumption to each treatment. -/
  treatmentWouldDelayFurther : Bool
  /-- A qualifying own/partner reservation under s. 17(1)(a)(i). -/
  canRebookOwnWithin9h : Bool
  /-- A qualifying same-airport reservation under s. 17(1)(a)(ii). -/
  canRebookAnyWithin48h : Bool
  /-- A qualifying own/partner reservation under s. 18(1). -/
  canRebookOwnWithin48h : Bool
  /-- Whether the arrangements offered under s. 17(1) accommodate travel needs. -/
  alternatesAccommodateNeeds : Bool
  /-- Away from origin and further travel pointless under ss. 17(2)(a), 18(1.2). -/
  strandedMidTripPointless : Bool
  /-- A fallback reservation was already confirmed before this election, s. 18(1.3). -/
  fallbackConfirmed : Bool := false
  /-- For a delay, the passenger was notified of delayed arrival under s. 12(2)(d). -/
  notifiedArrivalDelayed : Bool := true
  /-- A s. 19(3) request was filed before the first anniversary. -/
  timelyClaim : Bool := true
  otherRegime : OtherRegime := .ineligible
  deriving Repr, DecidableEq

/-- Sections 10(3)(a), 11(3)–(5)(a), 12(2)–(4)(a), 13(1). All modeled
disruptions concern an affected passenger. -/
def requiresSection13Info (_e : DisruptionEvent) : Bool := true

/-- Section 13(2). While neither stopping condition has occurred, count 30-minute
intervals since the start of the delay and compare with updates already made.
This count alone cannot detect an earlier late update. -/
def updateOutstanding (kind : DisruptionKind) (elapsed updates : Nat)
    (newDepartureSet arrangementsMade : Bool) : Bool :=
  kind == .delay && !newDepartureSet && !arrangementsMade && updates < elapsed / 30

/-- Sections 11(3)(b), 11(4)(b), 12(2)(b), 12(3)(b). -/
def section14Applies (kind : DisruptionKind) (category : ControlCategory)
    (notice : Minutes) : Bool :=
  category != .outsideControl && kind != .denialOfBoarding && notice < hours 12

def triggersSection14 (e : DisruptionEvent) : Bool :=
  section14Applies e.kind e.category e.noticeBeforeDeparture

/-- Sections 14(1), (3). The caller supplies the interpretation of the wait clock. -/
def section14MealDue (kind : DisruptionKind) (category : ControlCategory)
    (notice wait : Minutes) (wouldDelay : Bool) : Bool :=
  section14Applies kind category notice && wait ≥ hours 2 && !wouldDelay

/-- Section 14(1). Food, drink and access to communication. -/
def entitledFoodAndCommDelayCancel (e : DisruptionEvent) : Bool :=
  section14MealDue e.kind e.category e.noticeBeforeDeparture
    e.waitAfterOrigDeparture e.treatmentWouldDelayFurther

/-- Sections 14(2), (3). Accommodation and transfers have no two-hour wait test. -/
def entitledHotelDelayCancel (e : DisruptionEvent) : Bool :=
  triggersSection14 e && e.expectsOvernightWait && !e.treatmentWouldDelayFurther

/-- Sections 11(5)(b), 12(4)(b). Used for s. 15(1) and the s. 16 treatment reading. -/
def triggersSection15And16 (e : DisruptionEvent) : Bool :=
  e.category != .outsideControl && e.kind == .denialOfBoarding

/-- Section 15(1). Solicitation trigger only. -/
def mustAskForVolunteers (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e

/-- Section 15(4)(a)–(d). Lower ranks board first. Apply the first matching
priority if several apply. This leaves ties within a group open. -/
def boardingPriority (unaccompaniedMinor disabilityOrSupport family previouslyDenied : Bool) : Nat :=
  if unaccompaniedMinor then 1
  else if disabilityOrSupport then 2
  else if family then 3
  else if previouslyDenied then 4
  else 5

/-- Sections 16(1), (3). No two-hour wait test for a passenger awaiting rebooking. -/
def entitledFoodAndCommDeniedBoarding (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e && !e.treatmentWouldDelayFurther

/-- Sections 16(2), (3). We read (2) in the context of (1) and the cross-references
in ss. 11 and 12, assuming an overnight wait for the alternate flight. -/
def entitledHotelDeniedBoarding (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e && e.expectsOvernightWait && !e.treatmentWouldDelayFurther

def entitledAnyTreatment (e : DisruptionEvent) : Bool :=
  entitledFoodAndCommDelayCancel e || entitledHotelDelayCancel e ||
  entitledFoodAndCommDeniedBoarding e || entitledHotelDeniedBoarding e

/-- Sections 11(3)–(5)(c), 12(2)–(4)(c). For a delay we use the departure
delay for the three-hour threshold unless a different metric is supplied. -/
def triggersSection17 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  e.category != .outsideControl &&
    (e.kind != .delay || (delayMinutes ≥ hours 3 && e.passengerDesiresAlternate))

/-- Sections 10(3)(b)–(c), 18(1). -/
def triggersSection18_1 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  e.category == .outsideControl &&
    (e.kind == .cancellation ||
      (e.kind == .delay && delayMinutes ≥ hours 3 && e.passengerDesiresAlternate))

/-- Sections 10(3)(d), 18(1.4). -/
def triggersSection18_1_4 (e : DisruptionEvent) : Bool :=
  e.category == .outsideControl && e.kind == .denialOfBoarding

/-- Sections 17(2), 18(1.1) and (1.3). An available right at the decision time
is independent of the passenger's election and the carrier's payment. -/
def hasRefundRight (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  match e.category with
  | .outsideControl =>
    triggersSection18_1 e delayMinutes && !e.canRebookOwnWithin48h && !e.fallbackConfirmed
  | .withinControlSafety | .withinControl =>
    triggersSection17 e delayMinutes && !e.alternatesAccommodateNeeds

/-- Selected carrier duties under ss. 17–18. Unbounded here means no numeric
departure window. Requirements such as next available or as soon as feasible remain. -/
inductive RebookingOrRefund where
  | noneRequired
  | ownOrPartnerWithin9h                  -- s. 17(1)(a)(i)
  | anyCarrierSameAirportWithin48h        -- s. 17(1)(a)(ii)
  | anyCarrierNearbyAirportUnbounded      -- s. 17(1)(a)(iii)
  | ownOrPartnerUnbounded                 -- s. 17(1)(b), s. 18(1.1)(b)
  | ownOrPartnerWithin48h                 -- s. 18(1)
  | anyCarrierSameOrNearbyUnbounded       -- s. 18(1.1)(a)
  | refundUnusedPortion                   -- s. 17(2)(b), s. 18(1.1)
  | refundFullAndReturnFlight             -- s. 17(2)(a), s. 18(1.2)
  deriving Repr, DecidableEq, BEq

private def refundDuty (e : DisruptionEvent) : RebookingOrRefund :=
  if e.strandedMidTripPointless then .refundFullAndReturnFlight else .refundUnusedPortion

/-- Section 17(1)–(2). Once the offered arrangements fail the needs test the duty
is a refund. Whether it was requested or actually paid is a separate fact. -/
def resolveSection17 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  if !triggersSection17 e delayMinutes then .noneRequired
  else if hasRefundRight e delayMinutes then refundDuty e
  else if e.carrier == .small then .ownOrPartnerUnbounded
  else if e.canRebookOwnWithin9h then .ownOrPartnerWithin9h
  else if e.canRebookAnyWithin48h then .anyCarrierSameAirportWithin48h
  else .anyCarrierNearbyAirportUnbounded

/-- Section 18(1)–(1.4). A timely election selects the refund branch for a
qualifying delay or cancellation. Subsection (1.4) addresses rebooking alone.
This does not test any further right under a tariff or any ancillary refund. -/
def resolveSection18 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  if hasRefundRight e delayMinutes && e.category == .outsideControl && e.outcome.electedRefund then
    refundDuty e
  else if triggersSection18_1 e delayMinutes || triggersSection18_1_4 e then
    if triggersSection18_1_4 e && e.carrier == .small then .ownOrPartnerUnbounded
    else if e.canRebookOwnWithin48h then .ownOrPartnerWithin48h
    else if e.carrier == .large then .anyCarrierSameOrNearbyUnbounded
    else .ownOrPartnerUnbounded
  else .noneRequired

def resolveRebookingOrRefund (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  match e.category with
  | .outsideControl => resolveSection18 e delayMinutes
  | .withinControlSafety | .withinControl => resolveSection17 e delayMinutes

/-- Section 18.1(1). Cost of a purchased service on a ticket rebooked under s. 17 or 18. -/
def additionalServiceRefund (cost : CAD) (rebooked received paidAgain : Bool) : CAD :=
  if rebooked && (!received || paidAgain) then cost else 0

/-- Section 18.2(1). The alternative method requires written disclosure of value and
availability of the original method, plus written acknowledgement and choice. -/
def validRefundMethod (toPurchaser originalMethod disclosedInWriting
    nonExpiring confirmedInWriting : Bool) : Bool :=
  toPurchaser && (originalMethod || (disclosedInWriting && nonExpiring && confirmedInWriting))

/-- Section 18.2(2). Whole calendar days after the day the obligation arises. -/
def refundDeadlineDays : Nat := 30

end Appr
