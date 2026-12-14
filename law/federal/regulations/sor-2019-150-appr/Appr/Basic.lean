/-!
# Air Passenger Protection Regulations (SOR/2019-150) — Core Types, Definitions, Liability & Schedule

Source: Consolidated official XML from Department of Justice Canada
(`justicecanada/laws-lois-xml`, Consolidation Date: 2025-07-25, including SOR/2022-134).

Covers:
- Section 1: Definitions (`large carrier`, `small carrier`, `denial of boarding`, `s. 1(4)` upgrade)
- Section 2: Carrier liability (`operating`, `joint/solidary`, `issuing`)
- Section 3: Other passenger rights regimes (`s. 3(3)`)
- Section 4: Application to charter flights
- Sections 32–33 & Schedule: Designated provisions & Administrative Monetary Penalties (AMPs)
-/

namespace Appr

/-- Exact Canadian dollars (whole dollars, matching all statutory amounts in SOR/2019-150). -/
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

/--
Substantive passenger-facing obligation sections (sections 5 through 24) and s. 3(3).
-/
def substantiveObligationSections : List Nat :=
  [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]

/--
Section 2(1): Operating carrier is liable for sections 7 to 22 and 24.
Note: Section 23 (lost or damaged baggage) is explicitly omitted from the text of s. 2(1)!
-/
def operatingCarrierLiable (sec : Nat) : Bool :=
  (7 ≤ sec && sec ≤ 22) || sec == 24

/--
Section 2(2): Under a commercial agreement, operating and contracting carriers are
jointly and severally (or solidarily) liable ONLY for sections 7, 22, and 24.
-/
def jointCommercialLiability (sec : Nat) : Bool :=
  sec == 7 || sec == 22 || sec == 24

/--
Section 2(3): Issuing carrier of a ticket is liable for sections 5 and 6.
-/
def issuingCarrierLiable (sec : Nat) : Bool :=
  sec == 5 || sec == 6

/--
Complete Section 2 liability assignment for a given section number.
Returns the list of carrier roles assigned liability under s. 2(1)–(3).
-/
def section2AssignedRoles (sec : Nat) (underCommercialAgreement : Bool) : List LiableCarrierRole :=
  (if issuingCarrierLiable sec then [.issuingCarrier] else []) ++
  (if operatingCarrierLiable sec then [.operatingCarrier] else []) ++
  (if underCommercialAgreement && jointCommercialLiability sec then [.jointOperatingAndPartner] else [])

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

/--
Sections 32–33 & Schedule: Designated provisions for Administrative Monetary Penalties (AMPs).
We list the section-level coverage of the Schedule (Items 1–89, as amended by SOR/2022-134).
-/
inductive ProvisionRef where
  | s3_3   -- Prohibition on refusing APPR compensation due to other passenger rights regime
  | s4_2
  | s5
  | s6
  | s7
  | s8
  | s9_1
  | s9_3
  | s13
  | s14
  | s15
  | s16
  | s17
  | s18
  | s18_1
  | s18_2
  | s19
  | s20
  | s21
  | s22
  | s23
  | s24
  | s28_1_a_to_c
  | s28_1_d_to_f
  | s28_2_to_3
  | s29
  | s30
  | s31
  deriving Repr, DecidableEq, BEq

/-- Maximum AMP penalty in CAD `(corporation, individual)` per Schedule Items 1–89.
Returns `none` if the provision is NOT designated in the Schedule. -/
def scheduleMaxAmp : ProvisionRef → Option (CAD × CAD)
  | .s3_3         => none               -- NOT designated in Schedule!
  | .s4_2         => some (25000, 5000) -- Item 1
  | .s5           => some (25000, 5000) -- Items 2–8
  | .s6           => some (25000, 5000) -- Item 9
  | .s7           => some (25000, 5000) -- Items 10–11
  | .s8           => some (25000, 5000) -- Items 12–16
  | .s9_1         => some (25000, 5000) -- Items 17–18
  | .s9_3         => some (25000, 5000) -- Item 19
  | .s13          => some (25000, 5000) -- Items 20–27
  | .s14          => some (25000, 5000) -- Items 28–30
  | .s15          => some (25000, 5000) -- Items 31–34
  | .s16          => some (25000, 5000) -- Items 35–37
  | .s17          => some (25000, 5000) -- Items 38–44, 46
  | .s18          => some (25000, 5000) -- Items 47–53
  | .s18_1        => some (25000, 5000) -- Items 53.1–53.3
  | .s18_2        => some (25000, 5000) -- Items 53.4–53.5
  | .s19          => some (25000, 5000) -- Items 54–62
  | .s20          => some (25000, 5000) -- Items 63–68
  | .s21          => some (25000, 5000) -- Item 69
  | .s22          => some (25000, 5000) -- Items 70–72
  | .s23          => some (25000, 5000) -- Items 73–74
  | .s24          => some (25000, 5000) -- Items 75–78
  | .s28_1_a_to_c => some (25000, 5000) -- Items 79–81
  | .s28_1_d_to_f => some (5000, 1000)  -- Items 82–84
  | .s28_2_to_3   => some (5000, 1000)  -- Items 85–86
  | .s29          => some (5000, 1000)  -- Item 87
  | .s30          => some (5000, 1000)  -- Item 88
  | .s31          => some (5000, 1000)  -- Item 89

end Appr
