import Appr.Basic

/-!
# Bilingual Equivalence Verification — English (SOR/2019-150) vs. French (DORS/2019-150)

Under s. 133 of the *Constitution Act, 1867* and s. 13 of the *Official Languages Act*,
both the English and French versions of Canadian federal regulations are equally authoritative.

This module formalizes selected provisions **independently** from the exact English text
(`sources/SOR-2019-150.en.txt`) and the exact French text (`sources/DORS-2019-150.fr.txt`)
so `Appr/Issues.lean` can formally prove concrete divergences between the two authoritative texts:

1. **s. 18.1(2)** — Lower class of service refund:
   - EN: *"refund **the difference in the cost** of the applicable portion of the ticket"*
   - FR: *"rembourse **la portion applicable du titre de transport**"* (omits price difference!)

2. **s. 28(1)(f)** — Advertising disclosure of uncollected published taxes/fees:
   - EN: *"must be paid **at the point of origin or departure**"*
   - FR: *"doivent être payés **au point de départ ou d'arrivée**"* (departure or ARRIVAL!)

3. **s. 17(1)(a)(i) & s. 18(1)** — Rebooking departure window:
   - EN: *"departs **within nine hours / 48 hours of** the departure time"* (symmetric: `|t - t₀| ≤ w`)
   - FR: *"dont le départ a lieu **dans les neuf / quarante-huit heures suivant** l'heure de départ"*
     (strictly after: `t₀ ≤ t ≤ t₀ + w`)

4. **s. 17(1)(a)(ii)** — 48-hour competitor rebooking anchor timestamp:
   - EN: *"departs within 48 hours **of the departure time that is indicated on that original ticket**"*
   - FR: *"dont le départ a lieu **dans les quarante-huit heure** [sic]"* (omits anchor timestamp!)

5. **s. 27(2)(b)** — Advertising exemption for package travel:
   - EN: *"any accommodation, surface transportation or **entertainment activity**"*
   - FR: *"tout hébergement, transport terrestre ou **autre activité**"* (any other activity!)

6. **s. 15(1)** — Volunteer solicitation before denying boarding:
   - EN: *"asked **all passengers** if they are willing to give up their seat"*
   - FR: *"demandé **aux autres passagers** si l'un d'eux accepterait de laisser son siège"*

7. **s. 14(1)** — Two-hour wait threshold for food/drink/communication:
   - EN: *"a **passenger has waited** two hours after the departure time"*
   - FR: *"**il s'est écoulé** deux heures depuis l'heure de départ"* (clock elapsed regardless of waiting)
-/

namespace Appr.Bilingual

/-! ### 1. Section 18.1(2): Refund for Lower Class of Service -/

/-- EN s. 18.1(2): "refund the difference in the cost of the applicable portion of the ticket." -/
def s18_1_2_refund_EN (origPortionPrice lowerClassPortionPrice : CAD) : CAD :=
  origPortionPrice - lowerClassPortionPrice

/-- FR art. 18.1(2): "rembourse la portion applicable du titre de transport."
Omits "la différence de prix" (compare FR art. 22(3) which explicitly writes "la différence de prix"). -/
def s18_1_2_refund_FR (origPortionPrice _lowerClassPortionPrice : CAD) : CAD :=
  origPortionPrice

/-! ### 2. Section 28(1)(f): Uncollected Published Taxes/Fees in Advertisements -/

inductive PaymentLocation where
  | origin
  | departure
  | arrival
  deriving Repr, DecidableEq, BEq

/-- EN s. 28(1)(f): "must be paid at the point of origin or departure" -/
def s28_1_f_mustDisclose_EN (loc : PaymentLocation) : Bool :=
  loc == .origin || loc == .departure

/-- FR art. 28(1)f): "doivent être payés au point de départ ou d'arrivée" -/
def s28_1_f_mustDisclose_FR (loc : PaymentLocation) : Bool :=
  loc == .departure || loc == .arrival

/-! ### 3. Sections 17(1)(a)(i) and 18(1): "within X hours of" (EN) vs. "dans les X heures suivant" (FR) -/

/-- EN s. 17(1)(a)(i) / s. 18(1): "within `windowMin` of `origDep`" — symmetric interval around `origDep`. -/
def rebookWindowSatisfied_EN (origDep newDep : Timestamp) (windowMin : Minutes) : Bool :=
  (newDep - origDep).natAbs ≤ windowMin

/-- FR art. 17(1)a)(i) / art. 18(1): "dans les `windowMin` suivant `origDep`" — strictly non-negative offset. -/
def rebookWindowSatisfied_FR (origDep newDep : Timestamp) (windowMin : Minutes) : Bool :=
  origDep ≤ newDep && newDep ≤ origDep + (windowMin : Int)

/-! ### 4. Section 17(1)(a)(ii): Missing Anchor Timestamp in French -/

/-- EN s. 17(1)(a)(ii): explicitly anchored to `origDep` ("within 48 hours of the departure time
that is indicated on that original ticket"). -/
def s17_1_a_ii_deadline_EN (origDep : Timestamp) : Timestamp :=
  origDep + (hours 48 : Int)

/-- FR art. 17(1)a)(ii): says only "dans les quarante-huit heure" [sic], omitting the anchor.
If anchored to `rebookingDecisionTime` (or notice time), it diverges whenever `anchor ≠ origDep`. -/
def s17_1_a_ii_deadline_FR_anchoredTo (anchor : Timestamp) : Timestamp :=
  anchor + (hours 48 : Int)

/-! ### 5. Section 27(2)(b): Package Travel Advertising Exemption -/

inductive BundledComponent where
  | accommodation
  | surfaceTransportation
  | entertainmentActivity
  | medicalOrEducationalOrConferenceActivity
  deriving Repr, DecidableEq, BEq

/-- EN s. 27(2)(b): exempts accommodation, surface transportation, or entertainment activity. -/
def s27_2_b_exempt_EN (comp : BundledComponent) (nonIncidental : Bool) : Bool :=
  nonIncidental && match comp with
  | .accommodation | .surfaceTransportation | .entertainmentActivity => true
  | .medicalOrEducationalOrConferenceActivity => false

/-- FR art. 27(2)b): exempts accommodation, surface transportation, or *any other activity*
("ou autre activité qui n'est pas liée au service aérien"). -/
def s27_2_b_exempt_FR (_comp : BundledComponent) (nonIncidental : Bool) : Bool :=
  nonIncidental

/-! ### 6. Section 15(1): Volunteer Solicitation Scope -/

/-- EN s. 15(1): carrier must have asked *all* passengers (`∀ p ∈ passengers, asked p`). -/
def s15_1_satisfied_EN (passengers : List Nat) (asked : Nat → Bool) (_denied : Nat) : Bool :=
  passengers.all asked

/-- FR art. 15(1): carrier must have asked *the other* passengers (`∀ p ∈ passengers, p ≠ denied → asked p`). -/
def s15_1_satisfied_FR (passengers : List Nat) (asked : Nat → Bool) (denied : Nat) : Bool :=
  passengers.all (fun p => p == denied || asked p)

/-! ### 7. Section 14(1): Wait-Time Trigger for Delay/Cancellation Treatment -/

/-- EN s. 14(1): "a passenger has waited two hours after the departure time" (requires actual waiting). -/
def s14_1_waitMet_EN (passengerWaitedAfterOrigDep : Minutes) : Bool :=
  passengerWaitedAfterOrigDep ≥ hours 2

/-- FR art. 14(1): "il s'est écoulé deux heures depuis l'heure de départ" (elapsed clock time). -/
def s14_1_waitMet_FR (clockElapsedSinceOrigDep : Minutes) : Bool :=
  clockElapsedSinceOrigDep ≥ hours 2

end Appr.Bilingual
