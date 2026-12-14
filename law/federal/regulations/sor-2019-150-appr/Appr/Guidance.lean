import Appr.Classification

/-!
# Canadian Transportation Agency examples • Multiple causes

Section 7 of [Types and Categories of Flight Disruption](https://otc-cta.gc.ca/eng/publication/types-and-categories-flight-disruption-a-guide)
identifies the primary reason for the disruption or late arrival. Duration,
missed connections, and relationships between events matter. These are two
specific benchmarks for the APPR ss. 10–12 model. They do not implement an
agency decision procedure for arbitrary itineraries.
-/

namespace Appr.Guidance

/-- Section 7, one flight. For independent scheduling and snow delays, use the
longer contribution as in the example. A tie needs more evidence. -/
def schedulingAndSnow (m : MultiCauseDelay) : Option ControlCategory :=
  if m.outsideControlMinutes > m.withinControlMinutes then some .outsideControl
  else if m.withinControlMinutes > m.outsideControlMinutes then some .withinControl
  else none

/-- Section 7, two flights. If the passenger still makes the connection, an
independent consolidation delay on the second flight determines their lateness.
The supplied slack is the scheduled transfer time less the minimum connection
time. A missed connection or lack of a second delay needs separate analysis. -/
def weatherThenConsolidation (weather consolidation slack : Minutes) :
    Option (ControlCategory × Minutes) :=
  if weather ≤ slack + consolidation ∧ 0 < consolidation then
    some (.withinControl, consolidation)
  else none

end Appr.Guidance
