# Cinq questions de rédaction

[English](FINDINGS.md) · [Règlement sur la protection des passagers aériens, juillet 2025](sources/README.md) · [Les 23 cas](README.md#case-register)

Le degré de confiance exprime notre appréciation de la nécessité de revoir le libellé. Il est **très élevé** quand une limite ou une liste diffère expressément, et **élevé** quand un calcul manque ou qu’une lecture est en cause. Lean vérifie les conséquences de lectures précises. Les droits de chaque passager restent à déterminer. Tous les montants sont en dollars canadiens. Les exemples interactifs s’ouvrent dans une copie locale du dépôt.

## Confiance très élevée

<a id="tarmac"></a>

### Faut-il offrir aux passagers de débarquer ?

Trois heures après la fermeture des portes dans un aéroport canadien, les passagers peuvent débarquer en sécurité et l’équipage peut maintenir les services à bord. Les deux versions du paragraphe 9(2) disent **moins de** (*less than*). La [section 4 du guide anglais de l’Office](https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide) dit **no later than** (« au plus tard »).

| Décollage prévu après la fermeture des portes | Règlement, FR et EN | Explication du guide |
|---|---|---|
| 3 h 44 | Offre facultative | Offre facultative |
| **3 h 45** | **Offre obligatoire** | **Offre facultative** |
| 3 h 46 | Offre obligatoire | Offre obligatoire |

Pour une prévision unique en minutes entières, Lean démontre que seule la minute 225 sépare les deux lectures. Le règlement a préséance. Le guide devrait-il reprendre la limite indiquée dans sa propre annexe ?

[Essayer ce cas](explorer/index.html#case/tarmac?lang=fr) · [FR](sources/DORS-2019-150.fr.txt#L91-L101) · [EN](sources/SOR-2019-150.en.txt#L91-L101) · [Preuve](Appr/ContextCases.lean#L112) · [Exemples](Appr/ContextCases.lean#L128)

<a id="fees"></a>

### Faut-il annoncer les frais payables à destination ?

Une publicité interactive présente un tarif Toronto–Montréal–Paris. Supposons des frais obligatoires publiés que l’annonceur ne perçoit pas. L’alinéa 28(1)f) mentionne le **départ ou l’arrivée**, alors que l’anglais dit **origin or departure**.

| Lieu du paiement | Lecture littérale du français | Lecture littérale de l’anglais |
|---|---|---|
| Montréal, correspondance | Frais à indiquer | Frais à indiquer |
| **Paris, destination finale** | **Frais à indiquer** | **Aucune obligation selon f)** |

Montréal compte ici comme point d’arrivée et de départ. Une [ancienne note d’interprétation de l’Office en anglais](https://otc-cta.gc.ca/eng/publication/air-transportation-regulations-air-services-price-advertising-interpretation-note?wbdisable=true) inclut les frais à l’arrivée. La portée juridique de l’alinéa reste à établir. Faudrait-il nommer expressément l’arrivée en anglais ?

[Essayer ce cas](explorer/index.html#case/fees?lang=fr) · [FR](sources/DORS-2019-150.fr.txt#L392-L413) · [EN](sources/SOR-2019-150.en.txt#L392-L413) · [Preuve](Appr/BilingualCases.lean#L39)

## Confiance élevée

<a id="refund"></a>

### Quelle indemnité verser si le passager ne prend aucun vol ?

Un transporteur refuse l’embarquement pour un motif qui lui est attribuable et qui ne relève pas de la sécurité. Le vol proposé ne répond pas aux besoins du passager. Le paragraphe 12(4) exige une indemnité. Le paragraphe 17(2) prévoit un remboursement. L’article 20 établit le minimum selon le **retard à l’arrivée**.

| Trajet direct | Texte de juillet 2025 | Projet de décembre 2024 |
|---|---|---|
| **Remboursement admissible reçu** | **Montant indéterminé** | **900 $ proposés** |
| Arrivée avec cinq heures de retard | 900 $ | 900 $ proposés |

On suppose que les conditions de chaque texte sont remplies, sans exception, paiement ni confirmation préalables. Sans arrivée, aucun retard ne se mesure. La preuve ne permet pas de conclure à une indemnité nulle. Faudrait-il fixer un minimum comme le fait [l’alinéa 16(2)a) proposé](https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-fra.html) ?

[Essayer ce cas](explorer/index.html#case/refund?lang=fr) · [Art. 12 FR](sources/DORS-2019-150.fr.txt#L163-L168) / [EN](sources/SOR-2019-150.en.txt#L163-L168) · [Art. 17 FR](sources/DORS-2019-150.fr.txt#L228-L231) / [EN](sources/SOR-2019-150.en.txt#L228-L231) · [Art. 20 FR](sources/DORS-2019-150.fr.txt#L300-L313) / [EN](sources/SOR-2019-150.en.txt#L300-L313) · [Remboursement](Appr/PassengerCases.lean#L50) · [Comparaison avec le projet](Appr/Proposal2024.lean#L45) · [Arrivée](Appr/Proposal2024.lean#L70)

<a id="packages"></a>

### Un forfait avec billet d’entrée échappe-t-il aux règles de publicité ?

Une publicité destinée au public offre un vol au départ du Canada et l’entrée à un événement sans lien avec le vol. L’alinéa 27(2)b) vise une **autre activité** sans lien avec le service aérien. L’anglais vise une **entertainment activity** qui ne lui est pas accessoire.

| Événement inclus | Lecture du français | Lecture de l’anglais |
|---|---|---|
| **Congrès professionnel** | **Exemption** | **Règles applicables** |
| Concert | Exemption | Exemption |

L’exemple classe le congrès parmi les activités professionnelles et le concert parmi les divertissements. L’exemption devrait-elle s’étendre aux événements professionnels ?

[Essayer ce cas](explorer/index.html#case/packages?lang=fr) · [FR](sources/DORS-2019-150.fr.txt#L381-L388) · [EN](sources/SOR-2019-150.en.txt#L381-L388) · [Preuve](Appr/BilingualCases.lean#L105)

<a id="downgrade"></a>

### Quelle somme rembourser en cas de déclassement ?

Le segment coûtait 1 200 $. Le paragraphe 18.1(2) mentionne **la portion applicable** sans préciser la soustraction. L’anglais indique **difference in the cost**.

| Tarif de la classe inférieure | Différence de prix | Segment entier, hypothèse |
|---|---|---|
| 400 $ | 800 $ | 1 200 $ |
| 600 $ | 600 $ | 1 200 $ |

Le [guide de l’Office](https://otc-cta.gc.ca/fra/publication/guide-sur-retards-et-annulations-vol) et [l’étude d’impact](https://gazette.gc.ca/rp-pr/p2/2022/2022-06-22/html/sor-dors134-fra.html) retiennent la différence de prix. Lean démontre que l’écart entre les deux calculs correspond exactement au tarif de la classe inférieure. Faudrait-il préciser la soustraction en français ?

[Essayer ce cas](explorer/index.html#case/downgrade?lang=fr) · [FR](sources/DORS-2019-150.fr.txt#L268-L269) · [EN](sources/SOR-2019-150.en.txt#L268-L269) · [Preuve](Appr/BilingualCases.lean#L10) · [Exemple](Appr/BilingualCases.lean#L15)
