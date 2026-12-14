# What can the APPR model teach us?

**A record of how late a passenger arrived cannot reconstruct the protections this model assigns.** We can demonstrate the information loss by holding that delay fixed and constructing histories with different results. This makes the model useful for reviewing a form, a claims system or a proposed amendment. We can ask which facts a decision needs, and find a pair of cases that a simpler process would mistakenly treat alike.

The results below refer to [selected clauses in the July 2025 snapshot](sources/README.md) under explicit assumptions. They describe conditional minimums before any more favourable tariff. A model can establish a difference and isolate its cause. Whether the distinction is desirable, how often it matters and what an adjudicator would decide require other evidence.

## 1. Four passengers can arrive together and face four different outcomes

Fix a large carrier, a cancellation within its control, an overnight wait, a qualifying replacement from the same airport and arrival twelve hours late. Assume a timely claim, no previous compensation for the same event and no additional delay from providing care. Change only the notice and whether the cancellation was required for safety.

| Reason | Notice before departure | Meals, communication and overnight accommodation | Inconvenience minimum | Replacement branch |
|---|---|---|---|---|
| Ordinary | 11 h 59 | Yes | $1,000 | Same airport, within 48 h |
| Ordinary | 12 h 00 | No | $1,000 | Same airport, within 48 h |
| Safety | 11 h 59 | Yes | Ineligible | Same airport, within 48 h |
| Safety | 12 h 00 | No | Ineligible | Same airport, within 48 h |

[Lean checks all four rows](Appr/Interactions.lean#L24). One minute of notice removes care in both rows where it was available. Changing the safety assessment affects compensation and leaves the care result alone. A single yes/no question about eligibility loses information. For example, denying inconvenience compensation in the third row still leaves the carrier with care and rebooking duties.

There is another distinction inside care. On the same facts, expected overnight accommodation can be due from the outset, while food and communication require a two-hour wait. [The proof varies the wait over every whole minute](Appr/Interactions.lean#L36). A claims form that asks only how long the passenger waited would miss the forward-looking overnight assessment.

**Design implication.** Give care, rebooking, refund and compensation separate decisions with reasons. Record the notice time, expected overnight wait, actual wait and arrival separately. [Try the notice comparison](explorer/index.html#notice).

## 2. Denied boarding has a measurable premium even for identical lateness

Compare otherwise eligible passengers arriving the same positive number of minutes late. Use the arrival tables in ss. 19(1) and 20(1), excluding refunds and previous payments. For either carrier size, Lean proves

**4 × denied-boarding minimum ≥ 9 × delay or cancellation minimum.**

Where the delay amount is positive, the denied-boarding amount is at least **2.25 times** as high. This is the best possible uniform multiplier. Equality occurs precisely for a large carrier from three hours up to, but excluding, six hours. The $900 and $400 tiers attain it. Below three hours the delay table pays zero, so division would obscure the comparison. [Proof for every positive minute and both sizes](Appr/Interactions.lean#L48).

The [2019 impact analysis under denied boarding](https://gazette.gc.ca/rp-pr/p2/2019/2019-05-29/html/sor-dors150-eng.html) describes heightened inconvenience and compensation starting at zero hours. This helps explain the distinction. It does not establish that 2.25 is the socially optimal ratio. The practical question is whether the evidence distinguishes a passenger denied a seat because of a shortage from a passenger affected by a cancelled flight. Losing that distinction can change several duties at once.

## 3. A forecast can have lasting financial consequences

Suppose a passenger denied boarding arrives five hours late. The ordinary arrival tier is $900. Under the modeled one-way adjustment in ss. 20(3)–(5), the arrival estimate used for a prior payment or written confirmation can change the final minimum.

| Prior estimate of arrival delay | Prior tier | Actual delay | Modeled final minimum |
|---|---|---|---|
| 5 h 59 | $900 | 5 h | $900 |
| 6 h 00 | $1,800 | 5 h | $1,800 |

The model is equivalent to applying the tier to the later of the estimated and actual arrivals. Increasing the estimate by one minute raises the result by **at most $900** for any actual arrival. These two rows attain the bound. [Proof and witness](Appr/Interactions.lean#L63) · [Try changing the forecast](explorer/index.html#estimate).

That is a reason to preserve the timestamp and amount attached to each communication. A final arrival record alone cannot support an audit. This proof says nothing about whether airlines manipulate estimates. To investigate that hypothesis, compare forecasts with subsequent arrivals on both sides of the six- and nine-hour thresholds, accounting for rounding, route and time remaining when the forecast was made.

## 4. The refund comparison changes direction twice

For each size, the qualifying refund minimum equals the first nonzero delay tier. The delay of the flight a passenger could have taken belongs to the alternative history. It cannot be entered as an actual arrival for someone who took a refund.

| Arrival delay if flown | Large carrier, flown vs refunded | Small carrier, flown vs refunded |
|---|---|---|
| Under 3 h | $0 vs $400 | $0 vs $125 |
| 3 h to under 6 h | $400 vs $400 | $125 vs $125 |
| 6 h to under 9 h | $700 vs $400 | $250 vs $125 |
| 9 h or more | $1,000 vs $400 | $500 vs $125 |

[The proof covers all signed offsets](Appr/PassengerCases.lean#L134). A refund under s. 17(2) presupposes arrangements that fail the passenger’s needs. The s. 19 prerequisites must also hold. The table isolates inconvenience amounts, so it cannot tell us whether the passenger is better off, whether either option was available in a real case or whether a carrier saves money. A cost comparison would also need the fare returned, the cost of transporting the passenger, the disruption’s effect on the trip and the cost of any return to origin.

There is a useful lesson for writing theorems. Four unconstrained records can hit all four amounts in the last row with ordinary three- and nine-hour delays and no refunds. [The revised statement](Appr/PassengerCases.lean#L104) ties both outcomes to one cancellation and requires the refund conditions. A reviewer should always try to make a theorem true without the fact named in its title.

## 5. A proposed amendment can close one question and create a different boundary

The [December 2024 Canada Gazette proposal](https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-eng.html) is a separate experiment. Compare a single-leg denied boarding with no other exception, prior award or payment. The next destination and the final destination coincide.

- **Refund.** The pinned s. 20 arrival table has no arrival value to use after a qualifying refund. The draft explicitly supplies $900 for a qualifying proposed s. 14 refund. The baseline result is unresolved, so there is no established $900 increase.
- **Completed travel.** Proposed s. 16 matches the signed-offset reading for every arrival time. It differs from a reading that requires positive delay exactly for early or on-time arrival. This identifies the full set of inputs for which the choice matters. [Proofs and controls](Appr/Proposal2024.lean#L45)
- **Earlier disruption.** Under the recursive reading of pinned s. 10(2), each link requires direct attribution and reasonable mitigation. The proposed secondary exception asks whether the earlier flight itself was directly affected by a listed situation and whether the same aircraft was used or intended. A flight affected only indirectly cannot automatically restart the clock. [Model of proposed s. 18](Appr/Proposal2024.lean#L120)

Consider a later flight directly affected by a qualifying weather delay on the same aircraft. Hold the passenger’s actual arrival delay at nine hours and assume denial could not reasonably have been avoided. Under the draft, moving the **scheduled gap between flights** from 24 hours to 24 hours and one minute removes the large carrier’s modeled exception, producing a $2,400 minimum. The corresponding small-carrier exception remains. No change in passenger lateness is needed. [Try the proposal comparison](explorer/index.html#knockOn).

A legislative reviewer can now ask whether a sharp, size-dependent distinction based on scheduled separation is intended. The draft’s trade-off is visible even without forecasting how many passengers would be affected.

## 6. Legal context can change the question being proved

| Observation | What to investigate |
|---|---|
| The English and French regulation use a strict tarmac cutoff. The explanatory guide uses an inclusive one. | With a single takeoff estimate at the three-hour decision, the readings differ only at minute 225. Ask whether the [guide’s explanation](https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide) should track its annex more closely. |
| The French downgrade clause omits an explicit subtraction. | Both the [French impact analysis](https://gazette.gc.ca/rp-pr/p2/2022/2022-06-22/html/sor-dors134-fra.html) and the [French agency guide](https://otc-cta.gc.ca/fra/publication/guide-sur-retards-et-annulations-vol) support a fare difference. The whole-portion calculation measures the consequence of a hypothesis. |
| A damaged bag returned after ten days satisfies two printed conditions. | [2022 FCA 211](https://www.fca-caf.ca/en/pages/decisions/plain-language-decision-summaries/2022-fca-211) changes which APPR provision can be relied on. Separate any recovery under other sources. |
| A four-hour weather delay precedes a three-hour commercial delay. | If the passenger makes the connection, the shorter delay can explain all final lateness. The [agency example](https://otc-cta.gc.ca/eng/publication/types-and-categories-flight-disruption-a-guide) shows why adding minutes or choosing the longest delay is inadequate. |

**A useful test for the next amendment** is to name the intended change, prove exactly which cases change, and give a control where the outcome must stay the same. A proof of the boundary makes a focused question available for legal and policy review. It also tells an implementer which facts must remain in the record.
