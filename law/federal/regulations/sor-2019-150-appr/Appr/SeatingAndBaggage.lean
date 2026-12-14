import Appr.Basic

/-!
# Sections 22, 23, and 27–28 — Child Seating, Lost/Damaged Baggage, and Advertising

Models:
- Section 22(2): Seat proximity tiers for children under 14 (clean partition — positive invariant!)
- Section 23(1)–(2): Lost or damaged baggage compensation (dual-trigger overlap when baggage is
  temporarily lost ≤ 21 days AND arrives damaged!)
- Sections 27–28: Advertising exemptions & mandatory charge disclosures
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

structure BaggageClaim where
  baggageFeePaid : CAD
  carrierAdmitsLoss : Bool
  isLost : Bool
  lostDays : Nat
  isDamaged : Bool
  montrealLossOrDamageComp : CAD
  montrealDelayComp : CAD
  deriving Repr, DecidableEq

/-- Section 23(1): Applies if carrier admits loss, OR lost for > 21 days, OR damaged. -/
def triggersSection23_1 (b : BaggageClaim) : Bool :=
  b.carrierAdmitsLoss || (b.isLost && b.lostDays > 21) || b.isDamaged

/-- Section 23(2): Applies if baggage is lost for 21 days or less.
Note: Contains NO exclusion for baggage that is also damaged (triggering s. 23(1))! -/
def triggersSection23_2 (b : BaggageClaim) : Bool :=
  b.isLost && b.lostDays ≤ 21

/-- Minimum compensation required by s. 23(1) alone. -/
def section23_1_minComp (b : BaggageClaim) : CAD :=
  if triggersSection23_1 b then b.baggageFeePaid + b.montrealLossOrDamageComp else 0

/-- Minimum compensation required by s. 23(2) alone. -/
def section23_2_minComp (b : BaggageClaim) : CAD :=
  if triggersSection23_2 b then b.baggageFeePaid + b.montrealDelayComp else 0

end Appr
