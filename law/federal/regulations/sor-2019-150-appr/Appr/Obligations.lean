import Appr.Basic
import Appr.Classification

/-!
# Sections 10(3), 11(3)–(5), 12(2)–(4), and 13–18.2 — Information, Treatment, Volunteers, Rebooking & Refunds

Models the full obligation matrix triggered by sections 10, 11, and 12:
- Section 13: Information and 30-minute updates
- Section 14: Standards of treatment for delay/cancellation (< 12h notice, ≥ 2h wait, overnight hotel)
- Section 15: Denied boarding volunteer solicitation & boarding priority
- Section 16: Standards of treatment for denied boarding
- Section 17: Alternate travel arrangements & refunds (within carrier control / safety)
- Section 18: Alternate travel arrangements & refunds (outside carrier control — including SOR/2022-134)
- Section 18.1: Refunds for additional services & lower class of service
- Section 18.2: Refund payment method & 30-day deadline
-/

namespace Appr

/-- Facts describing a specific passenger's flight disruption event. -/
structure DisruptionEvent where
  carrier : CarrierSize
  category : ControlCategory
  kind : DisruptionKind
  /-- How many minutes before scheduled original departure the passenger was notified. -/
  noticeBeforeDeparture : Minutes
  /-- Departure delay in minutes (for `kind = .delay`). -/
  departureDelay : Minutes
  /-- Arrival delay at original ticket destination in minutes, if the passenger flies;
      `none` if the passenger does not complete the flight (e.g., takes a refund). -/
  arrivalDelay : Option SignedMinutes
  /-- Whether the passenger desires alternate travel arrangements or refund (for delays ≥ 3h). -/
  passengerDesiresAlternate : Bool
  /-- Wait elapsed after original scheduled departure time, in minutes (for s. 14(1)). -/
  waitAfterOrigDeparture : Minutes
  /-- Carrier expects passenger must wait overnight (for s. 14(2) and s. 16(2)). -/
  expectsOvernightWait : Bool
  /-- Providing treatment would further delay the passenger (s. 14(3), s. 16(3)). -/
  treatmentWouldDelayFurther : Bool
  /-- Can carrier rebook on own/partner carrier within 9h of original departure? (s. 17(1)(a)(i)) -/
  canRebookOwnWithin9h : Bool
  /-- Can carrier rebook on any carrier (same airport) within 48h? (s. 17(1)(a)(ii)) -/
  canRebookAnyWithin48h : Bool
  /-- Can carrier rebook on own/partner carrier within 48h? (s. 18(1)) -/
  canRebookOwnWithin48h : Bool
  /-- Do offered alternate arrangements accommodate passenger's travel needs? (s. 17(2)) -/
  alternatesAccommodateNeeds : Bool
  /-- Does passenger choose a refund when eligible? (s. 17(2), s. 18(1.1)) -/
  passengerChoosesRefund : Bool
  /-- Is passenger no longer at point of origin & travel no longer serves a purpose? (s. 17(2)(a), s. 18(1.2)) -/
  strandedMidTripPointless : Bool
  deriving Repr, DecidableEq

/-- Section 10(3)(a), 11(3)(a)/(4)(a)/(5)(a), 12(2)(a)/(3)(a)/(4)(a):
Information under section 13 is ALWAYS required across all categories and disruption kinds. -/
def requiresSection13Info (_e : DisruptionEvent) : Bool := true

/--
Whether s. 11(3)(b), 11(4)(b), 12(2)(b), or 12(3)(b) triggers section 14 treatment.
Requires:
- category is `withinControlSafety` or `withinControl` (NOT `outsideControl`!)
- kind is `delay` or `cancellation`
- passenger informed **strictly less than 12 hours** (`< 720 min`) before original departure.
-/
def triggersSection14 (e : DisruptionEvent) : Bool :=
  match e.category, e.kind with
  | .outsideControl, _ => false
  | _, .denialOfBoarding => false
  | _, .delay => e.noticeBeforeDeparture < hours 12
  | _, .cancellation => e.noticeBeforeDeparture < hours 12

/--
Section 14(1): Food, drink, and communication for delay/cancellation.
Requires s. 14 trigger, passenger waited ≥ 2h after original departure, and not excused by s. 14(3).
-/
def entitledFoodAndCommDelayCancel (e : DisruptionEvent) : Bool :=
  triggersSection14 e && (e.waitAfterOrigDeparture ≥ hours 2) && !e.treatmentWouldDelayFurther

/--
Section 14(2): Free hotel/comparable accommodation + airport transfers for delay/cancellation.
Requires s. 14 trigger (`< 12h` notice!), overnight wait expected, and not excused by s. 14(3).
-/
def entitledHotelDelayCancel (e : DisruptionEvent) : Bool :=
  triggersSection14 e && e.expectsOvernightWait && !e.treatmentWouldDelayFurther

/--
Whether s. 11(5)(b) or s. 12(4)(b) applies (triggering s. 15 volunteer rules and s. 16 treatment).
Notice: Section 10(3)(d) (denial of boarding outside control) does NOT trigger s. 15 or s. 16!
-/
def triggersSection15And16 (e : DisruptionEvent) : Bool :=
  match e.category, e.kind with
  | .withinControlSafety, .denialOfBoarding => true
  | .withinControl, .denialOfBoarding => true
  | _, _ => false

/-- Section 15(1): Must ask for volunteers before denying boarding. -/
def mustAskForVolunteers (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e

/-- Section 16(1): Food, drink, and communication for denied boarding (no 2-hour wait required). -/
def entitledFoodAndCommDeniedBoarding (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e && !e.treatmentWouldDelayFurther

/-- Section 16(2): Hotel accommodation for denied boarding. -/
def entitledHotelDeniedBoarding (e : DisruptionEvent) : Bool :=
  triggersSection15And16 e && e.expectsOvernightWait && !e.treatmentWouldDelayFurther

/-- Combined standard-of-treatment entitlements (food/comm, hotel). -/
def entitledAnyTreatment (e : DisruptionEvent) : Bool :=
  entitledFoodAndCommDelayCancel e || entitledHotelDelayCancel e ||
  entitledFoodAndCommDeniedBoarding e || entitledHotelDeniedBoarding e

/--
Whether s. 17 (within control / safety rebooking & refund) is triggered:
- s. 11(3)(c) / 12(2)(c): delay of ≥ 3h and passenger desires alternate arrangements
- s. 11(4)(c) / 12(3)(c): cancellation
- s. 11(5)(c) / 12(4)(c): denial of boarding

Note: ss. 10(3)(b), 11(3)(c), and 12(2)(c) say simply "a delay of three hours or more"
without explicitly stating whether that means *departure* delay or *arrival* delay!
We parameterize the delay metric via `delayMinutesFor3hTrigger`.
-/
def triggersSection17 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  match e.category, e.kind with
  | .outsideControl, _ => false
  | _, .delay => (delayMinutes ≥ hours 3) && e.passengerDesiresAlternate
  | _, .cancellation => true
  | _, .denialOfBoarding => true

/--
Whether s. 18(1) (outside-control delay/cancellation rebooking & refund) is triggered:
- s. 10(3)(b): delay of ≥ 3h and passenger desires alternate arrangements
- s. 10(3)(c): cancellation
-/
def triggersSection18_1 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  match e.category, e.kind with
  | .outsideControl, .delay => (delayMinutes ≥ hours 3) && e.passengerDesiresAlternate
  | .outsideControl, .cancellation => true
  | _, _ => false

/--
Whether s. 18(1.4) (outside-control denial of boarding rebooking ONLY — NO refund!) is triggered:
- s. 10(3)(d): denial of boarding due to situations outside carrier's control.
-/
def triggersSection18_1_4 (e : DisruptionEvent) : Bool :=
  e.category == .outsideControl && e.kind == .denialOfBoarding

/-- Kinds of rebooking / refund outcomes under sections 17 and 18. -/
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

/--
Section 17(1)–(2) rebooking and refund resolution (within carrier's control or safety).
-/
def resolveSection17 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  if !triggersSection17 e delayMinutes then
    .noneRequired
  else if !e.alternatesAccommodateNeeds && e.passengerChoosesRefund then
    if e.strandedMidTripPointless then .refundFullAndReturnFlight
    else .refundUnusedPortion
  else
    match e.carrier with
    | .large =>
      if e.canRebookOwnWithin9h then .ownOrPartnerWithin9h
      else if e.canRebookAnyWithin48h then .anyCarrierSameAirportWithin48h
      else .anyCarrierNearbyAirportUnbounded
    | .small =>
      .ownOrPartnerUnbounded

/--
Section 18(1)–(1.4) rebooking and refund resolution (outside carrier's control, incl. SOR/2022-134).
Critically:
- For delay/cancellation (`s. 18(1)`–`(1.2)`): refund is ONLY available if the carrier CANNOT
  rebook on own/partner carrier within 48 hours (`!e.canRebookOwnWithin48h`).
- For denial of boarding (`s. 10(3)(d)` + `s. 18(1.4)`): NO refund option exists at all,
  even when the carrier cannot rebook within 48 hours!
-/
def resolveSection18 (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  if triggersSection18_1 e delayMinutes then
    if e.canRebookOwnWithin48h then
      .ownOrPartnerWithin48h
    else if e.passengerChoosesRefund then
      if e.strandedMidTripPointless then .refundFullAndReturnFlight
      else .refundUnusedPortion
    else
      match e.carrier with
      | .large => .anyCarrierSameOrNearbyUnbounded
      | .small => .ownOrPartnerUnbounded
  else if triggersSection18_1_4 e then
    -- s. 18(1.4): Denial of boarding outside control — NO refund clause!
    match e.carrier with
    | .large =>
      if e.canRebookOwnWithin48h then .ownOrPartnerWithin48h
      else .anyCarrierSameOrNearbyUnbounded
    | .small =>
      .ownOrPartnerUnbounded
  else
    .noneRequired

/-- Combined rebooking/refund outcome across sections 17 and 18. -/
def resolveRebookingOrRefund (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) :
    RebookingOrRefund :=
  match e.category with
  | .outsideControl => resolveSection18 e delayMinutes
  | .withinControlSafety | .withinControl => resolveSection17 e delayMinutes

/-- Whether the passenger has a statutory right to a refund under s. 17(2) or s. 18(1.1). -/
def hasRefundRight (e : DisruptionEvent) (delayMinutes : Minutes := e.departureDelay) : Bool :=
  match e.category with
  | .outsideControl =>
    -- Only under s. 18(1.1), which requires s. 18(1) (delay/cancellation) AND inability to rebook within 48h!
    triggersSection18_1 e delayMinutes && !e.canRebookOwnWithin48h
  | .withinControlSafety | .withinControl =>
    triggersSection17 e delayMinutes && !e.alternatesAccommodateNeeds

/-- Section 18.2(2): Statutory deadline for paying refunds (30 days). -/
def refundDeadlineDays : Nat := 30

end Appr
