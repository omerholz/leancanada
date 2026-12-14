import Appr
import Lean.Data.Json

/-! Discrete scenarios for the offline explorer. Only Lean evaluates the rules. -/
open Lean Appr Appr.Issues

def money : Compensation → Json
  | .amount n => toJson n
  | .estimated n => json% {"estimate": $(toJson n)}
  | .notEligible => toJson "ineligible"
  | .refundPending => toJson "pending"
  | .refundUnresolved => toJson "unresolved"
  | .missingEvidence => toJson "unknown"

def notice (cat : ControlCategory) :=
  [60, 718, 719, 720, 721, 20160, 20161].map fun n =>
    let (food, hotel, cash, rebook) := Interactions.cancellationDuties cat n
    [toJson n, toJson food, toJson hotel, money cash, toJson (rebook == RebookingOrRefund.anyCarrierSameAirportWithin48h)]

def boarding :=
  ([none, some (-30), some 0, some 1, some 300, some 359, some 360, some 539, some 540] :
      List (Option Int)).map fun delay =>
    let e := deniedBoarding (delay.elim .refunded TripOutcome.arrived)
    [toJson delay, money (section20Compensation e), money (section20Compensation e .positiveDelay),
     money (Proposal2024.section16Compensation e false (refundUnder14 := delay.isNone))]

def refund (size : CarrierSize) :=
  ([60, 179, 180, 359, 360, 539, 540, 720] : List Int).map fun d =>
    [toJson d, toJson (section19_1_amount size d), toJson (section19_2_refundAmount size)]

def estimate :=
  ([300, 358, 359, 360, 361, 539, 540, 541] : List Int).map fun d =>
    let e := deniedBoarding (.arrived 300)
    [toJson d, money (section20Compensation e), money (section20Compensation e (priorExpected := some d))]

def tarmac :=
  [220, 223, 224, 225, 226, 227, 230].map fun n =>
    [toJson n, toJson (offerAtThreeHours .strict n), toJson (offerAtThreeHours .inclusive n)]

def fees :=
  [{ arrivalCharge with airport := "YUL" }, arrivalCharge].map fun fee =>
    [toJson fee.airport, toJson (torontoParisAd.mustInclude .en fee),
     toJson (torontoParisAd.mustInclude .fr fee)]

def packages :=
  [("conference", false), ("concert", true)].map fun (name, entertainment) =>
    let ad := { torontoParisAd with activity := some {
      entertainment, incidentalToFlight := false, relatedToFlight := false } }
    [toJson name, toJson (ad.covered .en), toJson (ad.covered .fr)]

def downgrade :=
  ([⟨1200, 400, by decide⟩, ⟨1200, 600, by decide⟩] : List Bilingual.Downgrade).map fun d =>
    [toJson d.lower, toJson d.fareDifference, toJson d.wholePortionHypothesis]

def waiting :=
  ([0, 14, 15, 16, 60, 75, 90] : List Int).map fun start =>
    let h := { delayedPassenger with waitStarted := start }
    [toJson start, toJson (h.minutes .personal), toJson (h.mealDue .personal), toJson (h.mealDue .elapsed)]

def knockOn :=
  [1380, 1439, 1440, 1441, 1500].map fun n =>
    let e := { deniedBoarding (.arrived 540) with category := ControlCategory.outsideControl }
    let draft := fun size => Proposal2024.section16Compensation { e with carrier := size }
      (Proposal2024.secondaryException size (Proposal2024.weatherLink n))
    [toJson n, money (section20Compensation e), money (draft .large), money (draft .small)]

def main : IO Unit := IO.println <| Json.compress <| Json.mkObj [
  ("notice", toJson (notice .withinControl)),
  ("safety", toJson (notice .withinControlSafety)),
  ("boarding", toJson boarding),
  ("large", toJson (refund .large)),
  ("small", toJson (refund .small)),
  ("estimate", toJson estimate),
  ("tarmac", toJson tarmac),
  ("fees", toJson fees),
  ("packages", toJson packages),
  ("downgrade", toJson downgrade),
  ("waiting", toJson waiting),
  ("knockOn", toJson knockOn)]
