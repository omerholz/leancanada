/-!
# Air Passenger Protection Regulations (SOR/2019-150) — Core Types, Definitions, Liability & Schedule

Source: Consolidated official XML from Department of Justice Canada
(`justicecanada/laws-lois-xml`, Consolidation Date: 2025-07-25, including SOR/2022-134).

Covers:
- Section 1: Definitions (`large carrier`, `small carrier`, `denial of boarding`, `s. 1(4)` upgrade)
- Section 2: Carrier liability (`operating`, `joint/solidary`, `issuing`)
- Section 3(3) and Canada Transportation Act s. 86.11(3): other regimes
- Section 4: Application to charter flights
- Sections 32–33 and Schedule are handled in Appr.SourceData.
-/

namespace Appr

/-- Whole CAD for statutory tiers and illustrative prices. Fractional fares are outside this model. -/
abbrev CAD := Nat

/-- Exact minutes (unsigned duration). -/
abbrev Minutes := Nat

/-- Signed time offset in minutes relative to a reference timestamp (e.g., scheduled departure).
Negative values indicate earlier than scheduled; positive values indicate later than scheduled. -/
abbrev SignedMinutes := Int

/-- Exact timestamps in minutes from an arbitrary epoch. -/
abbrev Timestamp := Int

/-- Helper constants for statutory time thresholds in minutes. -/
def hours (h : Nat) : Minutes := h * 60
def days (d : Nat) : Minutes := d * 24 * 60

/-- Section 1(2): Carrier size classification. -/
inductive CarrierSize where
  | large
  | small
  deriving Repr, DecidableEq, BEq

/--
Section 1(2): `large carrier` means a carrier that has transported a worldwide total of
two million passengers or more during *each* of the two preceding calendar years.
`small carrier` means any carrier that is not a large carrier.
-/
def classifyCarrierSize (passengersPrevYear1 passengersPrevYear2 : Nat) : CarrierSize :=
  if passengersPrevYear1 ≥ 2_000_000 ∧ passengersPrevYear2 ≥ 2_000_000 then
    .large
  else
    .small

/--
Section 1(4): A small carrier has the same obligations as a large carrier towards a passenger
that it carries on behalf of a large carrier under a commercial agreement with that carrier.
-/
def effectiveCarrierSize (operating : CarrierSize)
    (commercialAgreementWith : Option CarrierSize) : CarrierSize :=
  match operating, commercialAgreementWith with
  | .large, _ => .large
  | .small, some .large => .large
  | .small, _ => .small

/-- Core flight disruption events addressed in sections 10–21. -/
inductive DisruptionKind where
  | delay
  | cancellation
  | denialOfBoarding
  deriving Repr, DecidableEq, BEq

/--
Section 1(3): Statutory conditions for a `denial of boarding`.
-/
structure DenialOfBoardingFacts where
  occupiableSeats : Nat
  eligiblePresentPassengers : Nat -- checked in on time, confirmed reservation, valid docs, at gate on time
  passengerNotPermittedSeat : Bool
  deriving Repr, DecidableEq

def isDenialOfBoarding (f : DenialOfBoardingFacts) : Bool :=
  f.passengerNotPermittedSeat && (f.occupiableSeats < f.eligiblePresentPassengers)

/--
Section 2: Roles of carriers potentially liable to passengers.
-/
inductive LiableCarrierRole where
  | operatingCarrier            -- s. 2(1)
  | jointOperatingAndPartner    -- s. 2(2): jointly and severally / solidarily liable
  | issuingCarrier              -- s. 2(3)
  deriving Repr, DecidableEq, BEq

/-- Section numbers include the decimal insertions 18.1 and 18.2.
The second field is part of the section number, never a subsection. -/
structure SectionNumber where
  major : Nat
  insertion : Nat := 0
  deriving Repr, DecidableEq, BEq

/-- Printed s. 2 cross-reference domain. The numeric ranges are inclusive. -/
def obligationSections : List SectionNumber :=
  ((List.range 14).map fun n => ⟨5 + n, 0⟩) ++ [⟨18,1⟩, ⟨18,2⟩] ++
  ((List.range 6).map fun n => ⟨19 + n, 0⟩)

/-- Sections 2(1)–(3), limited to assignment by reference. `onBehalf` means
this passenger is carried for the other carrier under a commercial agreement.
Tariff terms and duties under other laws are outside the assignment list. -/
def section2AssignedRoles (s : SectionNumber) (onBehalf : Bool) : List LiableCarrierRole :=
  let issuing := s == ⟨5, 0⟩ || s == ⟨6, 0⟩
  let operating := (7 ≤ s.major && s.major < 22) || s == ⟨22, 0⟩ || s == ⟨24, 0⟩
  let joint := onBehalf && (s == ⟨7, 0⟩ || s == ⟨22, 0⟩ || s == ⟨24, 0⟩)
  (if issuing then [LiableCarrierRole.issuingCarrier] else []) ++
  (if operating then [LiableCarrierRole.operatingCarrier] else []) ++
  (if joint then [LiableCarrierRole.jointOperatingAndPartner] else [])

/-- Other passenger rights regime for the same event, s. 3(3).
Payment is a distinct fact from mere eligibility. -/
inductive OtherRegime where
  | ineligible | eligible | alreadyPaid
  deriving Repr, DecidableEq, BEq

/-- Only the cross-regime gate in Canada Transportation Act s. 86.11(3).
See sources/README.md for the external provision. -/
def canReceiveCompensation (other : OtherRegime) : Bool :=
  other != .alreadyPaid

/--
Section 4(1): Application of sections 2 to 24 to charter flights.
-/
structure CharterFlight where
  withinCanada : Bool
  toOrFromCanada : Bool
  atLeastOneSeatForResale : Bool
  atLeastOnePassengerBeganInCanada : Bool
  deriving Repr, DecidableEq

def apprAppliesToCharter (c : CharterFlight) : Bool :=
  (c.withinCanada && c.atLeastOneSeatForResale) ||
  (c.toOrFromCanada && c.atLeastOnePassengerBeganInCanada && c.atLeastOneSeatForResale)

end Appr
