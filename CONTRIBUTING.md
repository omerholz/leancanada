# Contributing to `leancanada`

All project additions and changes go through feature branches and Pull Requests targeting `main`.

## Adding a New Project

1. **Choose a domain path:**
   - Federal Acts: `law/federal/acts/<slug>/`
   - Federal Regulations: `law/federal/regulations/<instrument-id>-<slug>/` (e.g., `sor-2019-150-appr`)
   - Provincial / Territorial law: `law/provincial/<two-letter-code>/<slug>/` (e.g., `on`, `qc`, `bc`)
   - Non-law Canadian domains: create or reuse a clear top-level domain folder (e.g., `elections/<slug>/`, `transit/<slug>/`, `finance/<slug>/`, `standards/<slug>/`).
2. **Make it self-contained:** Include `lean-toolchain`, `lakefile.toml`, `README.md`, and a `sources/` directory pinning the exact primary text/data snapshot used.
3. **Trace every rule:** Cite the exact section/subsection (or clause/page) in docstrings.
4. **Separate literal formalization from fixes:** Model the *literal* text first so Lean exposes genuine gaps, ambiguities, and counterexamples; put proposed legislative/policy fixes in a separate module or PR.
5. **Verify before opening a PR:**
   - `lake build` succeeds with zero errors and zero warnings.
   - Zero `sorry`, `admit`, or custom `axiom` declarations in proofs.
   - Update the Projects table in the root `README.md`.
