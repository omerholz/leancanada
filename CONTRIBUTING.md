# Contributing to `leancanada`

All project additions and changes go through feature branches and Pull Requests targeting `main`.

## Adding a New Project

1. **Choose a domain path:**
   - Federal Acts: `law/federal/acts/<slug>/`
   - Federal Regulations: `law/federal/regulations/<instrument-id>-<slug>/` (e.g., `sor-2019-150-appr`)
   - Provincial / Territorial law: `law/provincial/<two-letter-code>/<slug>/` (e.g., `on`, `qc`, `bc`)
   - Non-law Canadian domains: create or reuse a clear top-level domain folder (e.g., `elections/<slug>/`, `transit/<slug>/`, `finance/<slug>/`, `standards/<slug>/`).
2. Include `lean-toolchain`, `lakefile.toml`, `README.md` and a `sources/` directory. Pin the source revision, applicable dates and checksums. Record any judicial decisions that affect the text and date any guidance or draft comparisons.
3. Use the conventional Lake layout, with `Foo/Bar.lean` defining `Foo.Bar`. Keep scripts in `scripts/` and model code in the package. Cite the exact clause in each rule's documentation. List which provisions, exceptions and evidence inputs remain outside the model.
4. Make the original text, interpretation choices, external guidance and proposed changes independently testable. A proposal belongs in a separate module. Compare it with the baseline on shared facts and retain at least one control where nothing should change.

## Reviewing a finding

| Question | What to record |
|---|---|
| What is the source? | Instrument, provision, snapshot, amendment and status. Include both languages where applicable. |
| What does the model assume? | Definitions, time origins, prerequisites, outcome, exclusions, and a plausible competing interpretation. |
| What did Lean establish? | A precise theorem, explicit witness or universal statement. Make the named event and relevant outcomes part of the proposition. |
| What would disprove the explanation? | Hold other facts fixed, test both sides of thresholds, and try to satisfy the statement without the claimed cause. Keep missing facts distinct from negative answers. |
| What kind of claim is it? | Separate model invariants, policy thresholds, deliberate design choices, drafting differences, open interpretations, judicial qualifications and model limitations. |
| What did a reviewer check? | Record the scope, reviewer and date of independent checks, any disagreement and follow-up. Identify machine-assisted checks explicitly. |

For bilingual instruments first read each language on its own, then compare the readings on one fact pattern. Look for agreement as well as disagreement. Record any shared interpretation and contextual evidence. The [APPR bilingual review](law/federal/regulations/sor-2019-150-appr/bilingual-review.md) illustrates this approach. Reserve claims about actual entitlements or defects for independent legal review.

## Before opening a pull request

Run these commands from the repository root with elan and Python 3.11+.

```bash
python3 scripts/verify.py --write
git diff --check
python3 scripts/verify.py
```

Review the generated changes and add the package to the root project table. The first command runs optional package `scripts/sources.py --write`, builds with warnings treated as errors, generates `THEOREMS.md` and runs optional `scripts/explorer.py --write`. The last command checks the same outputs without refreshing them. Source hashes are deliberately updated separately after source review.

The [audit](scripts/Audit.lean) checks compiled package declarations, including private helpers, against the standard `propext`, `Classical.choice` and `Quot.sound` allowlist. Unfinished proofs and custom axioms fail the check. The index lists named theorems with source locations. Use the [same checks as CI](.github/workflows/verify.yml) when adding a package with a different Lean version.
