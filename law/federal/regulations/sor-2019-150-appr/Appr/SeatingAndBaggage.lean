import Appr.Basic

/-!
# APPR ss. 22(2), 23 • Child seating and baggage

Only the age tiers for seating proximity are modeled. Case 15 distinguishes
the printed baggage provisions from the effect of 2022 FCA 211.
-/

namespace Appr

/-! ## Section 22(2): Child Seat Assignment Proximity Tiers -/

inductive SeatProximityTier where
  | adjacent         -- s. 22(2)(a): 4 years of age or younger
  | sameRowMax1Seat  -- s. 22(2)(b): 5 to 11 years of age
  | max1RowApart     -- s. 22(2)(c): 12 or 13 years of age
  deriving Repr, DecidableEq, BEq

def matchesS22_2_a (age : Nat) : Bool := age ≤ 4
def matchesS22_2_b (age : Nat) : Bool := 5 ≤ age && age ≤ 11
def matchesS22_2_c (age : Nat) : Bool := age == 12 || age == 13

def matchingS22Tiers (age : Nat) : List SeatProximityTier :=
  (if matchesS22_2_a age then [.adjacent] else []) ++
  (if matchesS22_2_b age then [.sameRowMax1Seat] else []) ++
  (if matchesS22_2_c age then [.max1RowApart] else [])

/-! ## Section 23: Lost or Damaged Baggage -/

/-- Facts for s. 23. A loss duration records a period during which the bag
was missing, including where the bag has since been returned. The two amounts
under the Carriage by Air Act or Convention are supplied externally. -/
structure BaggageClaim where
  baggageFeePaid : CAD
  carrierAdmitsLoss : Bool
  lostDays : Option Nat
  isDamaged : Bool
  lossOrDamageComp : CAD
  delayComp : CAD
  deriving Repr, DecidableEq

/-- Section 23(1) covers admitted loss, loss over 21 days, or damage. -/
def section23_1_minComp (b : BaggageClaim) : Option CAD :=
  if b.carrierAdmitsLoss || b.lostDays.any (· > 21) || b.isDamaged then
    some (b.baggageFeePaid + b.lossOrDamageComp)
  else none

/-- The Federal Court of Appeal held s. 23(2) beyond the agency's authority.
https://www.fca-caf.ca/en/pages/decisions/plain-language-decision-summaries/2022-fca-211
See also rules 120–121 of the CTA sample tariff for other potential obligations.
https://otc-cta.gc.ca/eng/publication/sample-tariff-rules-scheduled-services-passengers-baggage -/
inductive BaggageReading where
  | printedText
  | applyingFCA211
  deriving Repr, DecidableEq

/-- Section 23(2) as printed, or excluded in light of the judgment. A result
of none says nothing about delay damages under other instruments. The model
makes no assumption about adding the minima or reimbursing fees twice. -/
def section23_2_minComp (reading : BaggageReading) (b : BaggageClaim) : Option CAD :=
  match reading with
  | .printedText =>
    if b.lostDays.any (· ≤ 21) then some (b.baggageFeePaid + b.delayComp) else none
  | .applyingFCA211 => none

end Appr
