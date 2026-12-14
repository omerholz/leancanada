# Air passenger protection · Protection des passagers aériens

[English PDF](appr-en.pdf) · [PDF en français](rppa-fr.pdf) · [All four at a glance](preview.jpg)

Four posters explore what a passenger’s final arrival time leaves out. Each PDF contains four 8 × 10 inch pages. The individual PNGs are 1200 × 1500 pixels.

| English | Français | Lean proof |
|---|---|---|
| [The $900 minute](1-forecast-en.png) | [La minute à 900 $](1-forecast-fr.png) | [Maximum increase](../Appr/Interactions.lean#L63) · [Five-hour example](../Appr/Interactions.lean#L83) |
| [One delay, four outcomes](2-care-en.png) | [Un retard, quatre résultats](2-care-fr.png) | [Care, compensation and rebooking](../Appr/Interactions.lean#L24) |
| [At least 2.25× as much](3-boarding-en.png) | [Un rapport d’au moins 2,25](3-boarding-fr.png) | [Minimum ratio and equality case](../Appr/Interactions.lean#L48) |
| [The gap at 3 h 45](4-tarmac-en.png) | [L’écart à 3 h 45](4-tarmac-fr.png) | [Unique forecast](../Appr/ContextCases.lean#L112) · [Three examples](../Appr/ContextCases.lean#L128) |

## Reading the charts

These are conditional results of the [July 2025 APPR model](../sources/README.md). The model uses whole minutes and Canadian dollars. The amounts cover inconvenience, assume the remaining eligibility conditions and exclude any more favourable tariff. Individual facts and legal interpretation still matter. [Read the analysis](../LESSONS.md) or [change the examples](../explorer/index.html).

1. **Forecast.** The five-hour actual delay stays fixed. The estimate used for a prior payment or written confirmation rises from 5 h 59 to 6 h. The filled dot gives the applicable amount at six hours. The minimum jumps from $900 to $1,800. Without the prior step, it would be $900. The general bound uses the signed arrival offset reading.
2. **Cancellation.** With 11 h 59 of notice, care is due. At 12 h, neither care duty in s. 14 applies here. A safety requirement makes the passenger ineligible for inconvenience compensation in both columns. In all four cases the replacement departs from the same airport within 48 hours.
3. **Denied boarding.** Compare eligible completed trips at the same delay, before any adjustment. Both airline sizes share the denied boarding table. The delay and cancellation tables depend on size. Below three hours, their minimum is zero, so a ratio would be undefined.
4. **Tarmac.** The decision happens three hours after door closure. The columns show predicted total time until takeoff, measured from door closure. For a prediction of exactly 3 h 45, the regulation requires an offer in this model. Section 4 of the [Canadian Transportation Agency guide](https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide) includes that minute in the exception. The guide’s annex reproduces the stricter regulation.

**En français.** Ces résultats sont propres au modèle Lean du [règlement de juillet 2025](../sources/README.md). Les indemnités pour inconvénients supposent que les autres conditions sont remplies. Un tarif plus avantageux peut s’appliquer. Pour la quatrième affiche, la décision se prend après trois heures. Le modèle compare les deux versions du règlement à l’explication du guide anglais de l’Office. [Voir les hypothèses](../bilingual-review.md) · [Essayer les scénarios en français](../explorer/index.html)

![Four illustrated charts on prior compensation estimates, cancellation duties, minimum compensation ratios and the tarmac exception](preview.jpg)

## Recreate the posters

[render.mjs](render.mjs) reads the [Lean explorer export](../explorer/results.js) for the chart values. The captions and layout are editorial. Review them whenever the model changes. The Lean build has no browser or Node dependency.

To refresh the PDFs, PNGs and preview, run `python3 scripts/verify.py` at the repository root, then run the following in this folder using Node 24 and npm.

```sh
npm install --no-save --package-lock=false playwright@1.66.0 @fontsource-variable/dm-sans@5.3.1 @fontsource-variable/fraunces@5.3.2 @fontsource/ibm-plex-mono@5.3.2
npx playwright install chromium
node render.mjs
```

Set `CHROMIUM_PATH` to use an existing browser executable. Fonts are DM Sans, Fraunces and IBM Plex Mono. The [artwork](airports.jpg) came from the built-in image generation tool using this prompt. The script adds the text and charts separately.

<details>
<summary>Illustration prompt</summary>

```text
Use case: illustration-story
Asset type: a square sheet of four full-width panoramic spot illustrations for an editorial data story on Canadian air travel.
Primary request: Create one beautifully art-directed SQUARE sheet. Exactly FOUR edge-to-edge HORIZONTAL SCENES stacked vertically in one column, all SAME HEIGHT. Each illustration fills one quarter of the square and is an independent complete wide panorama in a 4:1 aspect ratio. No text anywhere. Straight edges between scenes at exactly 25%, 50%, 75%, no gutters, margins, frames or dividers. Keep the main action vertically centred within each short, wide strip.
First strip: Inside a bright Canadian airport. A striking closeup large round analogue station clock with just hands and tick marks, no numerals, hanging in the LEFT third in front of glass windows. Through the glass a white twin engine passenger jet, vermilion tail, climbs to the RIGHT against a turquoise sky, distant pale blue Canadian mountains, a few long cream streaks of clouds.
Second strip: Blue hour inside an airport departure lounge. Quiet rows of empty mid-century terminal seats to left, one seated passenger in a bright vermilion coat in profile, with a little rollaboard, watching a parked jet out the window, bright moon rising in deep navy night sky over mountains to right and runway pin lights. Distinctive graphic silhouettes.
Third strip: Sunlit aerial panorama above the Canadian Rockies with bold diagonals. A large dynamic single white twin-engine jetliner with vermilion tail, seen from above and slightly behind as it banks LEFT over a deep teal winding lake, angular snow peaks, large warm vermilion sun on right. No lettering or markings on the aircraft.
Fourth strip: View from INSIDE a plane waiting on the ground, passenger view over a large wing with vermilion wingtip sweeping from lower left to middle, airport runway with dashed markings and an elegant control tower at right, distant Canadian skyline on horizon in a warm apricot sunset. No window frame.
Style: Exceptionally refined mid-century Canadian travel poster, elegant modernist hard-edged screen print with subtle fine ink grain. Very strong and simple silhouette shapes, carefully designed negative shapes, warm cream paper, deep ink navy, teal, pale glacier blue, striking persimmon-red accents across all four strips. Graphic, evocative and timeless. No photographic realism, no 3D, no gradients, no outlines, no labels, no letters, no logos, no numbers, no flags, no watermarks. Four rows only.
```

</details>
