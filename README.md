# Lean Canada (`leancanada`)

Formalizing and reviewing Canadian laws, regulations, institutions, public programs, and standards in [Lean 4](https://lean-lang.org/) to machine-check invariants and uncover edge cases, drafting gaps, unintended incentives, and English/French bilingual divergences.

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
| Law — Federal Regulation | [`law/federal/regulations/sor-2019-150-appr`](law/federal/regulations/sor-2019-150-appr) | Air Passenger Protection Regulations (`SOR/2019-150` / `DORS/2019-150`): 5 verified invariants + 23 formally proved statutory issues & EN/FR bilingual divergences | Verified (`lake build`) |

## Quick Start

1. Install [elan](https://github.com/leanprover/elan) (the Lean 4 toolchain manager):
   ```bash
   curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh
   ```
2. Enter any project directory and build/verify all proofs:
   ```bash
   cd <project-path>
   lake build
   ```

## Principles & Workflow

- **Always use branches and Pull Requests:** Do not commit project work directly to `main`.
- **Pin primary sources:** Snapshot the exact statutory text, regulation XML (e.g., from [`justicecanada/laws-lois-xml`](https://github.com/justicecanada/laws-lois-xml)), or official specification inside the project's `sources/` folder so every Lean definition and theorem remains traceable.
- **No `sorry`s in verified theorems:** Every claimed invariant or counterexample must be kernel-checked by Lean 4 without custom axioms.
- **Check both official languages:** For federal Canadian laws and regulations, the English and French texts are equally authoritative (*Constitution Act, 1867*, s. 133; *Official Languages Act*, s. 13) — formalizing both independently is a high-leverage way to catch real statutory discrepancies.

See [CONTRIBUTING.md](CONTRIBUTING.md) for project conventions.
