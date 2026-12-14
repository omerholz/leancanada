# Lean Canada (`leancanada`)

Formalizing and reviewing Canadian laws, regulations, institutions, public programs, and standards in [Lean 4](https://lean-lang.org/) to machine-check invariants and uncover edge cases, drafting gaps, unintended incentives, and English/French bilingual divergences.

## What we discovered

**Canada’s Air Passenger Protection Regulations · July 2025**

Change one fact and compare the answers. These two examples show how a single word can change the result in the model.

| [Must the airline offer to let you off?](law/federal/regulations/sor-2019-150-appr/FINDINGS.md#tarmac) | [Must an ad disclose a fee paid on arrival?](law/federal/regulations/sor-2019-150-appr/FINDINGS.md#fees) |
|---|---|
| Three hours after the doors close, takeoff is forecast for **3 h 45** after closure. The regulation calls for an offer in this example. The agency guide’s explanation allows an exception. | On a Toronto–Montréal–Paris trip, a mandatory fee paid in **Paris** falls under the literal French wording of paragraph 28(1)(f). The English list omits arrival. |
| Move the forecast one minute either way and the readings agree. [Compare the three forecasts →](law/federal/regulations/sor-2019-150-appr/FINDINGS.md#tarmac) | Move the fee to **Montréal**, a connection, and both readings include it. [Compare both languages →](law/federal/regulations/sor-2019-150-appr/FINDINGS.md#fees) |

**[Try a case · Download the bilingual explorer](law/federal/regulations/sor-2019-150-appr/appr-explorer.zip?raw=true)** · [Review all five findings](law/federal/regulations/sor-2019-150-appr/FINDINGS.md) · [Lire les cinq constats](law/federal/regulations/sor-2019-150-appr/CONSTATS.md)

Unzip and open `Lean-Canada-APPR.html` in your browser. No installation required.

The confidence labels describe our editorial assessment of the wording. Lean checks the stated scenarios. A passenger’s legal rights still depend on interpretation and the facts.

## Repository Structure

This repository is organized as a multi-domain monorepo designed to scale across both **legal** and **non-legal** Canadian projects. Each project lives in its own self-contained Lean 4 / Lake package directory with its own `lean-toolchain`, `lakefile.toml`, pinned primary sources, and verification theorems.

```text
leancanada/
├── law/
│   ├── constitution/             # Constitutional provisions & division of powers
│   ├── federal/
│   │   ├── acts/                 # Federal Acts (e.g., OAS, Citizenship, ITA slices, Interpretation Act)
│   │   └── regulations/          # Federal Regulations (SOR / DORS)
│   ├── provincial/               # Provincial & territorial statutes/regulations (e.g., on/, qc/, bc/)
│   └── municipal/                # Municipal by-laws & frameworks
├── elections/                    # Seat allocation, riding redistribution, voting rules (future)
├── finance/                      # Benefits, tax/clawback interactions, CPP/RRSP/TFSA rules (future)
├── transit/                      # Fare rules, zones, capping, transfer policies (future)
├── standards/                    # Technical, civic, and administrative Canadian standards (future)
├── common/                       # Shared Lean 4 primitives (CAD, Canadian dates, bilingual helpers) (future)
└── ...                           # Additional top-level domains as new projects are added
```

Directories are created on demand as projects are added via Pull Requests.

## Projects

| Domain | Path | Description | Status |
|---|---|---|---|
| Federal regulation | [Air Passenger Protection Regulations](law/federal/regulations/sor-2019-150-appr) | SOR/2019-150 · Five baseline invariants and 23 case studies, including seven bilingual comparisons | Lean model checked · Legal review open |

### Start with the passenger examples

[See what the proofs teach us](law/federal/regulations/sor-2019-150-appr/LESSONS.md) or open [the bilingual explorer](law/federal/regulations/sor-2019-150-appr/explorer/index.html) in a browser from your local checkout. Try moving a cancellation notice from 11 hours 59 minutes before departure to exactly 12 hours. The rebooking duty and inconvenience amount stay the same while the treatment duties change.

## Verification

Install [elan](https://github.com/leanprover/elan) and Python 3.11 or later. From the repository root run

```bash
python3 scripts/verify.py
```

To compile a single package, run `lake build` in its directory. The full check also verifies source-derived data, builds modules outside umbrella imports, audits compiled axioms and compares generated theorem indexes and explorer data where present. Once the pinned Lean toolchain is installed the APPR checks work offline.

## How to read the results

Lean checks implications of explicit definitions. The selection of legal sources, translation into predicates and consequences for policy each need separate review. A counterexample may expose an assumption in the formalization itself. Keep text, judicial decisions, agency guidance and proposed amendments identifiable when comparing them.

Use feature branches and pull requests targeting `main`. See [CONTRIBUTING.md](CONTRIBUTING.md) for the evidence and verification workflow.
