import Appr.Obligations

/-!
# Readings of selected English and French clauses

Each comparison takes common facts. The functions encode possible readings of the
pinned texts. See `bilingual-review.md` for the wording, context and open questions.
-/

namespace Appr.Bilingual

/-- Section 18.1(2). Assume alternate travel in a lower class, with comparable
prices for the affected portion of the ticket. -/
structure Downgrade where
  original : CAD
  lower : CAD
  ordered : lower ≤ original

/-- Section 18.1(2) EN, also the fare-difference reading in the French CTA guide. -/
def Downgrade.fareDifference (d : Downgrade) : CAD := d.original - d.lower

/-- Article 18.1(2) FR. One hypothesis takes the applicable portion to mean
the whole price of the affected segment. -/
def Downgrade.wholePortionHypothesis (d : Downgrade) : CAD := d.original

/-- The two textual readings used for the advertising comparisons below. -/
inductive AdReading where
  | en
  | fr

/-- Section 27(2)(b). Restrict packages to air travel plus one activity.
The English and French qualifiers are separate factual judgments. -/
structure Activity where
  entertainment : Bool
  incidentalToFlight : Bool
  relatedToFlight : Bool

/-- Section 27. Public passenger fares advertised by the seller. Excludes
cargo, negotiated private fares and media providers. An empty activity
means a flight alone. Connections can be both arrivals and departures. -/
structure PriceAd where
  origin : String
  originInCanada : Bool
  connections : List String
  destination : String
  activity : Option Activity
  interactive : Bool
  /-- Section 28(5)(b). The ad names an accessible source for all s. 28(1) details. -/
  pointsToCompleteInfo : Bool

/-- Section 27(1)–(2)(b). Read EN as limited to entertainment activities
and FR "autre activité" as including other activities unrelated to the flight. -/
def PriceAd.covered (ad : PriceAd) (reading : AdReading) : Bool :=
  ad.originInCanada && match ad.activity, reading with
  | none, _ => true
  | some a, .en => !(a.entertainment && !a.incidentalToFlight)
  | some a, .fr => a.relatedToFlight

/-- Section 28(1)(f). The assumed charge and the airport where it must be paid. -/
structure Charge where
  airport : String
  published : Bool
  collectedByAdvertiser : Bool
  mandatoryForPassenger : Bool

/-- Sections 28(1)(f) and 28(5). Only inclusion in the ad itself is tested.
Assume a connection counts as a departure and an arrival for these purposes. -/
def PriceAd.mustInclude (ad : PriceAd) (reading : AdReading) (fee : Charge) : Bool :=
  ad.covered reading && fee.published && !fee.collectedByAdvertiser &&
    fee.mandatoryForPassenger && (ad.interactive || !ad.pointsToCompleteInfo) &&
    match reading with
    | .en => fee.airport == ad.origin || ad.connections.contains fee.airport
    | .fr => fee.airport == ad.origin || ad.connections.contains fee.airport ||
             fee.airport == ad.destination

/-- Sections 17(1)(a) and 18(1). Assume a reasonable route from the same
airport to the ticketed destination. All times use the same minute scale. -/
structure FlightOffer where
  original : Timestamp
  decision : Timestamp
  readyAtGate : Timestamp
  gateCloses : Timestamp
  departure : Timestamp
  seatAvailable : Bool

/-- Practical feasibility check for these examples. Both the decision and
the passenger's presence at the gate precede gate closure. -/
def FlightOffer.feasible (f : FlightOffer) : Bool :=
  f.seatAvailable && f.decision < f.gateCloses && f.readyAtGate < f.gateCloses &&
    f.gateCloses < f.departure

/-- Section 17(1)(a)(i) or 18(1), assuming the next available own/partner
flight. EN "within" admits a symmetric reading as a hypothesis. FR "suivant"
suggests a forward window, also plausible in EN. Both include the original time. -/
inductive WindowReading where
  | symmetric
  | forward

def FlightOffer.withinWindow (f : FlightOffer) (reading : WindowReading) (w : Minutes) : Bool :=
  f.feasible && (f.departure - f.original).natAbs ≤ w &&
    match reading with
    | .symmetric => true
    | .forward => f.original ≤ f.departure

/-- Section 17(1)(a)(ii), assuming no qualifying s. 17(1)(a)(i) reservation.
EN and the French CTA guide use scheduled departure. Decision time is a
hypothetical alternative for the locally unstated reference time in FR. -/
inductive DeadlineAnchor where
  | scheduledDeparture
  | decisionTime

/-- Section 17(1)(a)(ii). Compare forward windows with different anchors.
Case 19 separately considers departures before the original time. -/
def FlightOffer.byCompetitorDeadline (f : FlightOffer) (anchor : DeadlineAnchor) : Bool :=
  let start := match anchor with
    | .scheduledDeparture => f.original
    | .decisionTime => f.decision
  f.feasible && start ≤ f.departure && f.departure ≤ start + (hours 48 : Int)

/-- Sections 1(3), 15(1) and 15(4). Assume a controlled disruption, eligible
passengers present at the gate, none aboard, and equal boarding priority.
The roster gives distinct IDs in a predetermined order for breaking ties. -/
structure BoardingCall where
  present : List Nat
  seats : Nat
  asked : List Nat
  willing : List Nat

/-- Section 15(1). Only a passenger present and asked can volunteer here. -/
def BoardingCall.volunteers (c : BoardingCall) : List Nat :=
  c.present.filter fun p => c.asked.contains p && c.willing.contains p

/-- Section 15(4). For a one-seat shortage, select a passenger only after
checking responses. The tie-break is a scenario assumption. -/
def BoardingCall.selected? (c : BoardingCall) : Option Nat :=
  if c.present.length == c.seats + 1 && c.volunteers.isEmpty then c.present.head?
  else none

/-- Section 15(1). Audit a completed selection. Compare "all" with a reading
of "autres" relative to the eventual selection. No selection means no audit. -/
def BoardingCall.audit? (c : BoardingCall) : Option (Bool × Bool) :=
  c.selected?.map fun denied =>
    (c.present.all c.asked.contains, c.present.all fun p => p == denied || c.asked.contains p)

/-- Sections 12(2)(b) and 14(1)–(3). A checked-in passenger is notified before
departure and waits continuously at the airport from the indicated time. -/
structure WaitHistory where
  scheduled : Timestamp
  notified : Timestamp
  waitStarted : Timestamp
  now : Timestamp
  revised : Timestamp
  category : ControlCategory
  wouldDelayFurther : Bool

/-- Section 14(1). Personal waiting after scheduled departure is one EN
hypothesis. Elapsed time is the FR reading and an alternative EN reading. -/
inductive WaitReading where
  | personal
  | elapsed

def WaitHistory.minutes (h : WaitHistory) (reading : WaitReading) : Minutes :=
  let start := match reading with
    | .personal => max h.scheduled h.waitStarted
    | .elapsed => h.scheduled
  (h.now - start).toNat

/-- Sections 11(3)(b), 12(2)(b), 14(1) and 14(3). Check the timeline
and apply the ordinary meal rule with only the measure of waiting varied. -/
def WaitHistory.mealDue (h : WaitHistory) (reading : WaitReading) : Bool :=
  h.notified ≤ h.scheduled && h.scheduled ≤ h.now && h.waitStarted ≤ h.now &&
    h.now < h.revised && section14MealDue .delay h.category
      (h.scheduled - h.notified).toNat (h.minutes reading) h.wouldDelayFurther

end Appr.Bilingual
