# Five questions for drafters

[Français](CONSTATS.md) · [Air Passenger Protection Regulations, July 2025](sources/README.md) · [All 23 cases](README.md#case-register)

The ratings reflect editorial confidence that the wording deserves review. An explicit difference in a cutoff or list rates **very high**. A missing calculation or a difference that depends on interpretation rates **high**. Lean checks the consequences of specific readings. A passenger’s legal entitlement remains a separate question. Amounts are in Canadian dollars. Open the interactive examples in a local checkout.

## Very high confidence

<a id="tarmac"></a>

### Must the airline offer to let passengers off?

Three hours after the doors close at a Canadian airport, passengers can safely leave and the crew can continue providing care. Both versions of s. 9(2) use **less than** (*moins de*). The [agency guide, section 4](https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide) says **no later than**.

| Predicted takeoff after door closure | Regulation, EN and FR | Guide explanation |
|---|---|---|
| 3 h 44 | No offer required | No offer required |
| **3 h 45** | **Offer required** | **No offer required** |
| 3 h 46 | Offer required | Offer required |

For a single forecast in whole minutes, Lean proves that only minute 225 separates the readings. The regulation prevails. Should the guide use the same cutoff as its own annex?

[Try the case](explorer/index.html#case/tarmac?lang=en) · [EN](sources/SOR-2019-150.en.txt#L91-L101) · [FR](sources/DORS-2019-150.fr.txt#L91-L101) · [Proof](Appr/ContextCases.lean#L112) · [Examples](Appr/ContextCases.lean#L128)

<a id="fees"></a>

### Must the ad disclose a fee paid at the destination?

An interactive fare ad covers Toronto–Montréal–Paris. The seller does not collect a hypothetical mandatory published fee. Section 28(1)(f) says **origin or departure** in English and **départ ou arrivée** in French.

| Where the passenger pays | Literal English reading | Literal French reading |
|---|---|---|
| Montréal, connecting airport | Include the fee | Include the fee |
| **Paris, final destination** | **No duty under (f)** | **Include the fee** |

Montréal counts as both arrival and departure here. [Earlier agency guidance in English](https://otc-cta.gc.ca/eng/publication/air-transportation-regulations-air-services-price-advertising-interpretation-note?wbdisable=true) includes arrival fees. The example leaves the legal duty open. Should the English text mention arrival explicitly?

[Try the case](explorer/index.html#case/fees?lang=en) · [EN](sources/SOR-2019-150.en.txt#L392-L413) · [FR](sources/DORS-2019-150.fr.txt#L392-L413) · [Proof](Appr/BilingualCases.lean#L39)

## High confidence

<a id="refund"></a>

### How much compensation is due if the passenger never flies?

An airline denies boarding for a reason within its control, unrelated to safety. The replacement fails the passenger’s travel needs. Section 12(4) triggers compensation. Section 17(2) allows a refund. Section 20 calculates the minimum from **arrival delay**.

| Single-flight outcome | July 2025 text | December 2024 proposal |
|---|---|---|
| **Qualifying refund received** | **Amount unresolved** | **$900 proposed** |
| Arrived five hours late | $900 | $900 proposed |

Assume eligibility under each instrument, no exception and no prior payment or confirmation. A refund leaves no arrival to measure. Inferring a zero payment would go beyond the proof. Should the regulation specify a minimum for this case, as [proposed s. 16(2)(a)](https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-eng.html) does?

[Try the case](explorer/index.html#case/refund?lang=en) · [§12 EN](sources/SOR-2019-150.en.txt#L163-L168) / [FR](sources/DORS-2019-150.fr.txt#L163-L168) · [§17 EN](sources/SOR-2019-150.en.txt#L228-L231) / [FR](sources/DORS-2019-150.fr.txt#L228-L231) · [§20 EN](sources/SOR-2019-150.en.txt#L300-L313) / [FR](sources/DORS-2019-150.fr.txt#L300-L313) · [Refund proof](Appr/PassengerCases.lean#L50) · [Draft comparison](Appr/Proposal2024.lean#L45) · [Arrival comparison](Appr/Proposal2024.lean#L70)

<a id="packages"></a>

### Does adding an event exempt the ad?

A seller publicly advertises a flight from Canada with admission to an unrelated event. Section 27(2)(b) refers to an **entertainment activity** that is not incidental to the flight. French refers to an **autre activité** unrelated to the flight.

| Event in the package | English reading | French reading |
|---|---|---|
| **Professional conference** | **Ad rules apply** | **Exempt** |
| Concert | Exempt | Exempt |

The example treats the conference as business and the concert as entertainment. Should the exemption extend to professional events?

[Try the case](explorer/index.html#case/packages?lang=en) · [EN](sources/SOR-2019-150.en.txt#L381-L388) · [FR](sources/DORS-2019-150.fr.txt#L381-L388) · [Proof](Appr/BilingualCases.lean#L105)

<a id="downgrade"></a>

### What does a downgrade refund cover?

The original segment cost $1,200. Section 18.1(2) specifies the **difference in the cost** in English. French says **la portion applicable** without spelling out the subtraction.

| Lower fare | Fare difference | Full segment, hypothetical |
|---|---|---|
| $400 | $800 | $1,200 |
| $600 | $600 | $1,200 |

The [French agency guide](https://otc-cta.gc.ca/fra/publication/guide-sur-retards-et-annulations-vol) and [French impact analysis](https://gazette.gc.ca/rp-pr/p2/2022/2022-06-22/html/sor-dors134-fra.html) support the fare difference. Lean shows the full-segment hypothesis exceeds it by exactly the lower fare. Should the French clause state the subtraction explicitly?

[Try the case](explorer/index.html#case/downgrade?lang=en) · [EN](sources/SOR-2019-150.en.txt#L268-L269) · [FR](sources/DORS-2019-150.fr.txt#L268-L269) · [Proof](Appr/BilingualCases.lean#L10) · [Example](Appr/BilingualCases.lean#L15)
