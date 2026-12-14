# APPR-Lean: Formal Verification of Canada's Air Passenger Protection Regulations (SOR/2019-150 / DORS/2019-150)

A Lean 4 pilot formalizing Canada's **Air Passenger Protection Regulations** (`SOR/2019-150` / `DORS/2019-150`, consolidated to `2025-07-25` including `SOR/2022-134` from the official Department of Justice Canada XML repository `justicecanada/laws-lois-xml`) to machine-check statutory invariants and expose drafting defects, gaps, perverse incentives, and English/French legal divergences.

## Build & Verify

```bash
export PATH="$HOME/.elan/bin:$PATH"
lake build
```

All 28 theorems in `Appr/Issues.lean` build with Lean `4.36.0`, zero warnings, zero `sorry`s, and zero custom axioms.

## Project Structure

- `sources/SOR-2019-150.en.xml` & `sources/DORS-2019-150.fr.xml` — Official Justice Canada XML texts (English & French)
- `sources/SOR-2019-150.en.txt` & `sources/DORS-2019-150.fr.txt` — Extracted section-by-section plain text
- `Appr/Basic.lean` — Core types (`CAD`, `Minutes`, `CarrierSize`), `s. 1`, `s. 2` liability, `s. 3(3)`, `s. 4`, Schedule AMPs
- `Appr/Classification.lean` — `ss. 10–12` three-tier disruption control categories, knock-on chains, multi-cause delays
- `Appr/Tarmac.lean` — `ss. 8–9` tarmac delay & disembarkation rules
- `Appr/Obligations.lean` — `ss. 10–18.2` information, treatment, volunteers, rebooking & refunds
- `Appr/Compensation.lean` — `ss. 19–21` delay/cancellation compensation, denied boarding compensation, vouchers
- `Appr/SeatingAndBaggage.lean` — `ss. 22–23` child seating & lost/damaged baggage
- `Appr/Bilingual.lean` — Independent English vs. French formalizations of 7 divergent provisions
- `Appr/Issues.lean` — Master theorem suite: 5 positive invariants + 23 formally proved statutory issues

## Summary of Machine-Checked Findings (`Appr/Issues.lean`)

### Positive Invariants (Proved Universally)
1. `positive_s22_2_child_seating_exact_partition` (`s. 22(2)`): Exact disjoint partition of ages `< 14`.
2. `positive_s19_1_monotone_in_delay` (`s. 19(1)`): Delay compensation is monotone in arrival delay (absent refund override).
3. `positive_s19_1_large_gt_small` (`s. 19(1)`): Large carrier always owes strictly more than small carrier for ≥ 3h delays.
4. `positive_s20_monotone_and_ratchet` (`s. 20(1), (5)`): Denied boarding compensation is monotone and one-way upward ratchet.
5. `positive_s1_4_small_on_behalf_of_large` (`s. 1(4)`): Small operating carrier upgrades to large-carrier duties on codeshares.

### Formally Proved Statutory Issues (23 Theorems)

| # | Theorem | Provision(s) | Issue Summary |
|---|---|---|---|
| 1 | `issue_01_s2_omits_s23_baggage` | s. 2, s. 23, Sched. 73–74 | **Liability hole:** s. 2 assigns carrier liability for ss. 5–22 and 24, omitting s. 23 (baggage), despite $25k AMPs in the Schedule. |
| 2 | `issue_02_codeshare_no_joint_liability_for_disruptions` | s. 1(4), s. 2(2) | **Codeshare asymmetry:** Joint liability covers airport notices (s. 7), child seating (s. 22), and musical instruments (s. 24), but *not* disruptions/refunds/compensation (ss. 8–21). |
| 3 | `issue_03_s20_denied_boarding_refund_gap` | s. 12(4), s. 17(2), s. 20(1) | **Undefined case:** Unlike s. 19(2), s. 20 has *no* refund subsection; denied boarding + s. 17(2) refund leaves `arrivalDelay = none` and compensation undefined. |
| 4 | `issue_04_outside_control_denied_boarding_no_refund_volunteers_treatment` | s. 10(3)(d), ss. 15–16, s. 18(1.4) | **2022 amendment omission:** Outside-control denied boarding gives *no* 48h refund right (unlike cancellation/delay), *no* volunteer solicitation (s. 15(1)), and *no* treatment (s. 16). |
| 5 | `issue_05_s3_3_omitted_from_amp_schedule` | s. 3(3), Schedule | **Missing enforcement:** Prohibition on refusing compensation due to other passenger regimes (e.g., EU261) has no AMP in the Schedule. |
| 6 | `issue_06_s19_2_refund_slashes_compensation` | s. 19(1), s. 19(2) | **Perverse incentive / non-monotonicity:** Choosing a refund on a 12h+ disruption cuts compensation from $1,000 to $400 (large) or $500 to $125 (small). |
| 7 | `issue_07_s19_2_short_arrival_delay_refund_windfall` | s. 12(2)(c)–(d), s. 17(2), s. 19(2) | **Departure/arrival mismatch:** 3h departure delay + 1h arrival delay pays $0 if flying (s. 19(1)), but $400 if refunded ("Despite subsection (1)" in s. 19(2)). |
| 8 | `issue_08_s14_twelve_hour_cliff` | s. 11(4)(b), s. 12(3)(b), s. 14 | **12-hour notice cliff:** 11h59m vs. 12h00m notice drops food + hotel entitlements from full to zero even for stranded passengers. |
| 9 | `issue_09_s1_2_carrier_size_shock_downgrade` | s. 1(2) | **Two-year shock cliff:** One shock year below 2M passengers downgrades a 50M-passenger carrier to `small` for two calendar years. |
| 10 | `issue_10_failed_mitigation_classification_gap` | s. 10(2), s. 11(2), s. 12(1) | **Classification gap:** Failing mitigation on a knock-on from an outside-control/safety disruption has no explicit deeming rule placing it into s. 12(1). |
| 11 | `issue_11_knock_on_omits_earlier_denied_boarding` | s. 10(2), s. 11(2) | **Omitted trigger:** Knock-on rules cover earlier *delays or cancellations*, omitting an earlier *denial of boarding*. |
| 12 | `issue_12_unbounded_knock_on_recursion` | s. 10(2) | **Unbounded propagation:** No hop limit prevents a single weather delay from shielding arbitrarily long downstream chains (`∀ n : Nat`). |
| 13 | `issue_13_multi_cause_delay_ambiguity` | ss. 10–12 | **Multi-cause silence:** 2h outside-control + 2h within-control = 4h delay yields $0 or $400 depending on unwritten attribution rules. |
| 14 | `issue_14_s9_2_tarmac_anomalies` | s. 9(1)–(2) | **Tarmac drafting flaws:** s. 9(2) excuses post-landing disembarkation for imminent take-off without restricting to continuing passengers; point-in-time 3h→3h45 slip ambiguity. |
| 15 | `issue_15_s23_dual_trigger_lost_and_damaged` | s. 23(1), s. 23(2) | **Dual-trigger overlap:** Baggage lost ≤ 21 days *and* arriving damaged triggers both s. 23(1) and s. 23(2) with no mutual-exclusion guard. |
| 16 | `issue_16_s20_1_a_early_arrival_ambiguity` | s. 20(1)(a) | **Lower-bound ambiguity:** "delayed by less than six hours" has no `> 0` lower bound (early/on-time arrival: $900 vs. $0). |
| 17 | `issue_17_bilingual_s18_1_2_lower_class_refund` | s. 18.1(2) EN vs. FR | **Bilingual divergence (major):** EN refunds *"the difference in the cost of the applicable portion"* (`orig - lower`); FR refunds *"la portion applicable du titre de transport"* (`orig` — entire portion!). |
| 18 | `issue_18_bilingual_s28_1_f_arrival_tax_divergence` | s. 28(1)(f) EN vs. FR | **Bilingual divergence (major):** EN discloses taxes at *"origin or departure"*; FR discloses taxes at *"départ ou d'arrivée"* (departure or **arrival**!). |
| 19 | `issue_19_bilingual_rebooking_earlier_flight` | s. 17(1)(a)(i), s. 18(1) EN vs. FR | **Bilingual divergence:** EN *"within 9h/48h of"* permits earlier flights; FR *"dans les 9h/48h suivant"* requires strictly later departures. |
| 20 | `issue_20_bilingual_s17_1_a_ii_missing_anchor` | s. 17(1)(a)(ii) EN vs. FR | **Bilingual divergence:** EN anchors 48h competitor rebooking to original ticket departure; FR writes *"dans les quarante-huit heure"* [sic] with no anchor timestamp. |
| 21 | `issue_21_bilingual_s27_2_b_package_exemption` | s. 27(2)(b) EN vs. FR | **Bilingual divergence:** EN exempts air + *"entertainment activity"* packages; FR exempts air + *"autre activité"* (any non-incidental activity). |
| 22 | `issue_22_bilingual_s15_1_all_vs_other_passengers` | s. 15(1) EN vs. FR | **Bilingual divergence:** EN requires asking *"all passengers"* for volunteers; FR requires asking *"aux autres passagers"* (excluding the denied passenger). |
| 23 | `issue_23_bilingual_s14_1_waited_vs_elapsed` | s. 14(1) EN vs. FR | **Bilingual divergence:** EN requires *"a passenger has waited two hours"*; FR requires only *"il s'est écoulé deux heures"* (elapsed clock time). |

*(Additional minor drafting typo noted in text inspection: EN `s. 19(3)` cites "paragraph (1) or (2)" instead of "subsection (1) or (2)" — a false-friend mistranslation of FR "paragraphes (1) ou (2)".)*
