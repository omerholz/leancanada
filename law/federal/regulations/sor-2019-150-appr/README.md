# Air Passenger Protection Regulations in Lean 4

**SOR/2019-150 · DORS/2019-150** — Selected provisions in the July 2025 snapshot. Five baseline invariants and 23 case studies explore the consequences of particular readings. The cases include seven English–French comparisons. The findings are research questions and conditional results. Independent human legal review remains open.

[What the proofs teach us](LESSONS.md) · [Bilingual analysis](bilingual-review.md) · [Theorem index](THEOREMS.md) · [Sources and authority register](sources/README.md)

[Four illustrated findings](infographics/README.md) · [English PDF](infographics/appr-en.pdf) · [PDF en français](infographics/rppa-fr.pdf)

## What we discovered

| Finding | Compare the readings | Questions en français |
|---|---|---|
| Tarmac · §9(2) | [The one minute where the guide and regulation differ](FINDINGS.md#tarmac) | [Faut-il offrir de débarquer ?](CONSTATS.md#tarmac) |
| Airport fees · §28(1)(f) | [A fee payable only at the destination](FINDINGS.md#fees) | [Faut-il annoncer les frais à l’arrivée ?](CONSTATS.md#fees) |

[Review all five findings](FINDINGS.md) · [Lire les cinq constats](CONSTATS.md) · [Interactive review in a local checkout](explorer/index.html#review)

The reviews group the five drafting questions by editorial confidence. Each includes a concrete comparison, both statutory texts and the relevant Lean proofs. Confidence in a wording difference does not establish an individual entitlement.

## Try a case

[Download the bilingual explorer](appr-explorer.zip?raw=true), unzip it and open `Lean-Canada-APPR.html` in a browser. From a local checkout, open [explorer/index.html](explorer/index.html) directly. Both work offline without installing Lean. Choose English or French, then try the [tarmac forecast](explorer/index.html#case/tarmac) or [airport fee](explorer/index.html#case/fees). Change one fact at a time. Use **Review all five** to see the drafting questions.

**Evidence and confidence** shows both statutory excerpts offline. In a local file, **Copy GitHub link** shares a permanent bilingual review in the selected language with all input choices for that finding. From a web server, **Copy scenario link** includes the selected input and language. For example, `#case/fees?lang=fr&value=YUL` opens the Montréal comparison in French. The download links to GitHub for the full source files and proofs.

**More comparisons** keeps the original two-scenario explorer available. Its source links point into the checkout. A browser may download a Lean file when you follow a link.

- [Cancellation](explorer/index.html#notice) — Compare 11 h 59 with 12 h of notice. Change the reason while holding the time fixed.
- [Ticket refund](explorer/index.html#large) — Locate the interval where the two compensation tables give the same amount.
- [Prior payment](explorer/index.html#estimate) — Hold arrival fixed and vary the earlier forecast.
- [Proposed changes to denied boarding](explorer/index.html#boarding) and [later flights](explorer/index.html#knockOn) — Compare the snapshot with the December 2024 proposal.
- [Tarmac](explorer/index.html#tarmac) and [waiting time](explorer/index.html#waiting) — Compare readings of a time limit and a starting point.

**En français.** [Téléchargez l’explorateur](appr-explorer.zip?raw=true), décompressez le fichier et ouvrez `Lean-Canada-APPR.html` dans votre navigateur. Choisissez « Français » puis « Les cinq constats ». Les extraits du règlement sont accessibles hors ligne. « Copier le lien GitHub » permet de partager le constat en français. Chaque résultat provient du modèle Lean. Consultez la [lecture bilingue](bilingual-review.md) pour les hypothèses et les questions en suspens.

## Case register

The numbers preserve the original research questions. The [index](THEOREMS.md) links each number to one or more precise statements. The class describes the evidence behind the conclusion. A proved statement can still depend on a disputed reading.

| Case | Provision | Class | What survives review |
|---|---|---|---|
| 1 | 2, 23 | Cross-reference | Section 2 assigns no role by reference for s. 23. Section 23(1) has its own carrier duty. |
| 2 | 1(4), 2(2), 19 | Policy design | A qualifying passenger gets large-carrier amounts from the small operator. Joint responsibility has narrower scope. The [2019 impact analysis](https://gazette.gc.ca/rp-pr/p2/2019/2019-05-29/html/sor-dors150-eng.html) explains that choice. |
| 3 | 12(4), 17(2), 20 | Open interpretation | A completed refund leaves no arrival value. The model distinguishes this from a pending flight, a requested refund and missing evidence. |
| 4 | 10(3), 15–16, 18 | Policy distinction | Without qualifying rebooking, an outside-control cancellation can open a refund choice before fallback confirmation. The denial branch gives rebooking. A [tariff may add rights](https://otc-cta.gc.ca/eng/publication/denied-boarding-a-guide). |
| 5 | 3(3), 32–33, Act 86.11(3) | Cross-instrument | The Schedule has no entry for 3(3). The Act distinguishes eligibility abroad or elsewhere from prior payment for the same event. The schedule search alone cannot establish enforceability. |
| 6 | 17(2), 19 | Outcome comparison | Twelve hours late and a qualifying refund have different inconvenience minima. Carrier net cost remains unknown. |
| 7 | 12(2), 17(2), 19 | Interpretation | Using departure delay for the three-hour rebooking trigger, a one-hour late arrival and a completed refund can give $0 and $400 respectively. |
| 8 | 12(3), 14 | Threshold | In the overnight example, the only one-minute notice increase removing both care duties is 719 to 720. |
| 9 | 1(2), 1(4) | Threshold | One low year changes two rolling windows. Carrying this passenger for a large partner can remove the effect on compensation. |
| 10 | 10–12 | Evidence | If mitigation is unestablished, assess the later event on its own facts. An unknown result signals missing evidence. |
| 11 | 10(2), 11(2) | Scope | Prior denial of boarding cannot supply these two deeming rules. The current event can still be classified. |
| 12 | 10(2) | Conditional induction | A recursive reading propagates only under the specified assumptions at every hop. The [draft comparison](Appr/Proposal2024.lean) tests limits on attribution. |
| 13 | 10–12, 19 | Agency examples | Two additive hypotheses disagree. [Agency guidance](https://otc-cta.gc.ca/eng/publication/types-and-categories-flight-disruption-a-guide) considers primary cause and whether a connection was made. |
| 14 | 9 | Reading comparison | Separate the continuing aircraft, the passenger’s destination, a slipping forecast and the [guide’s cutoff](https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide). |
| 15 | 23 | Judicial qualification | The printed conditions overlap. Excluding s. 23(2) under [2022 FCA 211](https://www.fca-caf.ca/en/pages/decisions/plain-language-decision-summaries/2022-fca-211) removes one APPR minimum. No double payment is inferred. |
| 16 | 20(1) | Open interpretation | Positive-delay and signed readings disagree on early and on-time arrivals. The 2019 analysis supports inclusion at zero. The 2024 draft explicitly covers both. |
| 17 | 18.1(2) | Wording | A whole-portion hypothesis exceeds the fare difference by the lower fare. French guidance and impact analysis support the difference. |
| 18 | 27, 28(1)(f), (5) | Wording | A hypothetical charge payable only on arrival distinguishes readings of a covered interactive ad. The qualifying print ad supplies a control. |
| 19 | 17(1)(a)(i), 18(1) | Interpretation | Only a feasible earlier flight inside the symmetric window can distinguish that window from a forward one. |
| 20 | 17(1)(a)(ii) | Assumption | The decision-time anchor is hypothetical. The French guide and English text use scheduled departure. |
| 21 | 27(2)(b) | Wording | A conference package distinguishes the proposed activity tests. An unrelated concert satisfies both exemptions. |
| 22 | 15(1) | Process | Asking everyone can find a volunteer before selection. A retrospective exclusion assumes the eventual selection is known. |
| 23 | 14(1) | Interpretation | Both clocks agree for a passenger waiting by scheduled departure. A later start can separate them. |

## What is covered

| Module | Included | Outside the checks |
|---|---|---|
| [Basic](Appr/Basic.lean), [SourceData](Appr/SourceData.lean) | Selected ss. 1–4 facts, operator and partner roles, exact Schedule labels and amounts | Tariff comparison, separate enforcement powers and proof of individual passenger eligibility |
| [Classification](Appr/Classification.lean), [Guidance](Appr/Guidance.lean) | Independent present cause, earlier disruption, mitigation and two agency examples | Determining disputed facts from evidence or arbitrary network itineraries |
| [Tarmac](Appr/Tarmac.lean) | Selected ss. 8–9 conditions and forecast comparisons | Verification of services provided, priority ordering and pilot judgment |
| [Obligations](Appr/Obligations.lean) | Selected ss. 10–18.2 triggers, treatment, update counts, priorities, rebooking, refunds and payment method | Full communication content, actual service delivery, route search and calculation of calendar deadlines |
| [Compensation](Appr/Compensation.lean) | Sections 19–21 amounts, selected prerequisites, adjustment and voucher checks | Proof of timeliness, payment processing, taxes and fractional ticket prices |
| [SeatingAndBaggage](Appr/SeatingAndBaggage.lean) | Section 22(2) ages, s. 23 conditions and judicial status | Seat allocation and independently calculating Convention damages |
| [Bilingual](Appr/Bilingual.lean) | Seven paired readings, including selected advertising provisions | Complete advertising compliance and authoritative reconciliation of language versions |
| [Proposal2024](Appr/Proposal2024.lean) | Proposed s. 16 with selected s. 18 conditions | Full proposed regime or a conclusion about enactment |

[Issues](Appr/Issues.lean), [PassengerCases](Appr/PassengerCases.lean), [ContextCases](Appr/ContextCases.lean), [BilingualCases](Appr/BilingualCases.lean) and [Interactions](Appr/Interactions.lean) contain the main checks. The model uses whole minutes, signed offsets, whole Canadian dollars and explicit passenger outcomes. Helpers can be used separately. A caller must establish applicability and supply consistent facts. No passenger-specific legal decision is made.

## Verify and reproduce

With elan installed, run `lake build` here. For source, axiom, index and explorer verification run these commands at the repository root.

```bash
python3 scripts/verify.py
# After intentional changes, regenerate and inspect the diff
python3 scripts/verify.py --write
```

See the [source register](sources/README.md) for provenance and [contributor guide](../../../../CONTRIBUTING.md) for review conventions. The [Lean exporter](scripts/Export.lean) computes the outcomes. [The generator](scripts/explorer.py) packages them with declaration links and parallel extracts from the pinned regulation. The [editorial text](explorer/findings.js) supplies the questions, explanations and confidence levels.

### Browser checks

The optional [browser test](scripts/test-explorer.cjs) checks both languages at mobile and desktop widths, including the five findings, URL restoration and the seven original comparisons. Run from this package directory with Node and Playwright.

```sh
npm install --no-save --package-lock=false playwright@1.66.0
npx playwright install chromium
node scripts/test-explorer.cjs
```

Set `CHROMIUM_PATH` to use an existing browser executable. The verification command above also checks that the downloadable HTML matches the local explorer. When publishing a revised set of findings, update the `edition` permalink in `explorer/explorer.js` to the commit containing the reviewed texts and proofs before regenerating the download.
