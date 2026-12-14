"use strict";

// Each input selects a precomputed row. JS handles presentation only.
const pages = {
  notice: {
    title: ["Cancellation", "Annulation"], sections: "12(3), 11(4), 14, 17, 19",
    question: ["What changes with a minute more notice?", "Que change une minute de préavis de plus ?"],
    facts: ["A large carrier cancels a flight. The passenger waits overnight and arrives 12 hours late. The next suitable flight leaves after nine hours but within 48 hours, from the same airport.",
      "Un gros transporteur annule un vol. La personne attend toute la nuit et arrive avec 12 heures de retard. Le prochain vol convenable part du même aéroport après neuf heures, dans les 48 heures."],
    variant: [["Reason", "Motif"], ["Ordinary", "Ordinaire"], "safety", ["Safety required", "Sécurité requise"]],
    label: ["Notice", "Préavis"], defaults: [2, 3],
    fields: [["Food and communication", "Repas et communication"], ["Hotel and transfers", "Hôtel et transport"],
      ["Inconvenience minimum", "Indemnité minimale"], ["Rebook within 48 h", "Vol de remplacement dans les 48 h"]],
    lesson: ["Care requires less than 12 hours’ notice. Compensation for this non-safety cancellation still applies at exactly 14 days. Try changing the reason to safety while keeping the same times.",
      "Les soins dépendent d’un préavis inférieur à 12 heures. Le seuil d’indemnisation inclut le 14ᵉ jour. Essayez le motif de sécurité sans changer les heures."],
    limits: ["The carrier controls the disruption in both cases. Assume timely filing, no prior payment and no extra delay from providing care.",
      "La perturbation est attribuable au transporteur dans les deux cas. On suppose une demande à temps, aucun paiement antérieur et aucun retard causé par les soins."],
  },
  large: {
    title: ["Ticket refund", "Remboursement"], sections: "17(2), 19(1)–(2)",
    question: ["When do the two minimums coincide?", "Quand les deux indemnités sont-elles égales ?"],
    facts: ["Compare the arrival table for a passenger who flew with the flat amount for a passenger who received an eligible refund. The delay belongs only to the flown trip.",
      "Comparez le barème à l’arrivée au montant fixe en cas de remboursement admissible. Seul le voyage effectué a un retard à l’arrivée."],
    variant: [["Carrier", "Transporteur"], ["Large", "Gros"], "small", ["Small", "Petit"]],
    label: ["Arrival delay", "Retard à l’arrivée"], defaults: [3, 4],
    fields: [["Flew to destination", "Voyage effectué"], ["Ticket refunded", "Billet remboursé"]],
    lesson: ["Both sizes match from three hours up to, but excluding, six. The refund minimum is higher below that range and lower above it.",
      "Les montants coïncident de trois heures à moins de six heures. Le montant en cas de remboursement est supérieur avant cet intervalle et inférieur après."],
    limits: ["Amounts exclude the ticket price and transport costs. Each branch assumes its own eligibility, including unmet travel needs for a section 17(2) refund.",
      "Les montants excluent le prix du billet et les frais de transport. Chaque cas suppose ses conditions remplies, dont les besoins de voyage non satisfaits au paragraphe 17(2)."],
  },
  estimate: {
    title: ["Prior payment", "Paiement initial"], sections: "20(1), (3)–(5)",
    question: ["Can a forecast change the final payment?", "Une prévision peut-elle changer l’indemnité finale ?"],
    facts: ["A passenger denied boarding arrives five hours late in both scenarios. Change the arrival delay estimated when compensation was paid or confirmed in writing.",
      "Après un refus d’embarquement, la personne arrive avec cinq heures de retard dans les deux cas. Modifiez le retard prévu au moment du paiement ou de la confirmation écrite."],
    label: ["Estimated delay", "Retard prévu"], defaults: [2, 3],
    fields: [["Arrival table alone", "Barème à l’arrivée"], ["With the prior amount", "Avec le montant initial"]],
    lesson: ["A forecast of six hours can lock in a higher tier. Under the one-way adjustment reading, a one-minute increase can add at most $900.",
      "Une prévision de six heures peut garantir un montant supérieur. Selon cette lecture de l’ajustement à la hausse, une minute de plus peut ajouter au maximum 900 $."],
    limits: ["Assumes eligibility and a prior amount equal to the estimated tier. No inference about how accurately the carrier could forecast arrival.",
      "La personne est admissible et le montant initial correspond au barème prévu. La précision possible des prévisions demeure inconnue."],
  },
  boarding: {
    title: ["2024 proposal", "Projet de 2024"], sections: "20 · 2024 §16",
    question: ["Where would the draft clarify a payment?", "Dans quel cas le projet précise-t-il le paiement ?"],
    facts: ["A passenger denied boarding on a single flight takes an eligible refund or arrives on a replacement flight. Compare two readings of the snapshot with the December 2024 proposal.",
      "Après un refus d’embarquement sur un trajet direct, la personne obtient un remboursement admissible ou prend un autre vol. Comparez deux lectures du texte archivé au projet de décembre 2024."],
    label: ["Arrival or refund", "Arrivée ou remboursement"], defaults: [0, 2],
    fields: [["Signed offset reading", "Écart signé"], ["Positive delay required", "Retard positif exigé"], ["Draft minimum", "Minimum proposé"]],
    lesson: ["The draft gives an explicit amount for a qualifying refund. For arrivals it matches the signed reading at every offset and differs from the positive-delay reading only at or before the scheduled time.",
      "Le projet précise le montant pour un remboursement admissible. À l’arrivée, il concorde toujours avec l’écart signé et diverge du retard positif seulement si le vol est à l’heure ou en avance."],
    limits: ["Assumes no exception or higher prior amount. An open amount means this model finds no applicable arrival figure. The draft is a separate comparison.",
      "On suppose l’absence d’exception et de montant antérieur supérieur. « À préciser » indique que le barème ne donne pas de montant sans arrivée. Le projet est étudié séparément."],
    source: ["Canada Gazette · 2024", "https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-eng.html"],
  },
  knockOn: {
    title: ["Later flights", "Vols suivants"], sections: "10(2), 20 · 2024 §16, §18",
    question: ["How far can an earlier delay reach?", "Jusqu’où va l’effet d’un retard ?"],
    facts: ["Severe weather directly delays a flight. On a later flight using the same aircraft, a passenger is denied boarding as a direct result and arrives nine hours late. Compare scheduled departure times, measured from the first flight.",
      "Les intempéries retardent directement un vol. Sur un autre vol du même aéronef, une personne se voit refuser l’embarquement en conséquence directe et arrive neuf heures en retard. Comparez les heures de départ prévues par rapport au premier vol."],
    label: ["Scheduled gap", "Intervalle prévu"], defaults: [2, 3],
    fields: [["Snapshot · either size", "Texte archivé · les deux tailles"], ["Draft · large carrier", "Projet · gros transporteur"], ["Draft · small carrier", "Projet · petit transporteur"]],
    lesson: ["The draft’s 24-hour condition applies to the large carrier. A flight affected only indirectly cannot start that clock again. The passenger’s arrival delay stays the same.",
      "Le délai de 24 heures du projet vise le gros transporteur. Un vol touché uniquement par effet indirect ne peut relancer ce délai. Le retard à l’arrivée reste le même."],
    limits: ["Assume qualifying weather, reasonable mitigation, unavoidable denial, a single leg and no other exception or previous payment. The comparison concerns inconvenience compensation only.",
      "On suppose des intempéries admissibles, des mesures raisonnables, un refus inévitable, un seul segment et aucune autre exception ni indemnité antérieure. La comparaison vise seulement l’indemnité pour inconvénients."],
    source: ["Canada Gazette · 2024", "https://gazette.gc.ca/rp-pr/p1/2024/2024-12-21/html/reg1-eng.html"],
  },
  tarmac: {
    title: ["Tarmac", "Aire de trafic"], sections: "8, 9(1)–(4)",
    question: ["Must the carrier offer disembarkation?", "Faut-il offrir le débarquement ?"],
    facts: ["Three hours after doors close at a Canadian airport, it is possible to let passengers off and to continue care aboard. Vary the expected takeoff time since door closure.",
      "Trois heures après la fermeture des portes dans un aéroport canadien, le débarquement et le maintien des soins à bord sont possibles. Modifiez l’heure de décollage prévue depuis la fermeture des portes."],
    label: ["Takeoff after", "Décollage après"], defaults: [2, 3],
    fields: [["Regulation · under 3 h 45", "Règlement · moins de 3 h 45"], ["Guide · up to 3 h 45", "Guide · au plus 3 h 45"]],
    lesson: ["The readings differ only for an estimate exactly 225 minutes after door closure. One minute on either side brings them back into agreement.",
      "Les lectures divergent uniquement pour une prévision de 225 minutes après la fermeture des portes. Une minute de part et d’autre, elles concordent."],
    limits: ["A single estimate represents likelihood here. The second reading tests explanatory wording in section 4 of the agency guide.",
      "Une seule prévision représente ici la probabilité. La seconde lecture examine la formulation explicative de la section 4 du guide de l’Office."],
    source: ["CTA · Guide §4", "https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide"],
  },
  waiting: {
    title: ["Waiting time", "Temps d’attente"], sections: "12(2), 14(1), (3)",
    question: ["Whose clock measures the wait?", "Quand l’attente commence-t-elle ?"],
    facts: ["The passenger was notified one hour before departure of a three-hour delay within carrier control. At minute 135 after the scheduled departure, compare different times of starting to wait.",
      "La personne apprend une heure avant le départ que son vol aura trois heures de retard, attribuable au transporteur. À la minute 135 après le départ prévu, comparez différents débuts d’attente."],
    label: ["Start after departure time", "Début après l’heure prévue"], defaults: [2, 3],
    fields: [["Personal wait", "Attente personnelle"], ["Food · personal wait", "Repas · attente personnelle"], ["Food · elapsed time", "Repas · temps écoulé"]],
    lesson: ["The two clocks agree if the passenger was waiting by scheduled departure. Here a start after minute 15 leaves less than two hours of personal waiting.",
      "Les deux mesures concordent si la personne attendait déjà au départ prévu. Ici, si l’attente commence après la minute 15, elle dure moins de deux heures."],
    limits: ["These are interpretations of the bilingual wording. Assume timely check-in and no additional delay from treatment.",
      "Il s’agit de lectures possibles du texte bilingue. On suppose un enregistrement à temps et aucun retard supplémentaire causé par les soins."],
  },
};

const $ = selector => document.querySelector(selector);
let french = navigator.language.startsWith("fr");
const t = pair => pair[Number(french)];
const current = () => Object.hasOwn(pages, location.hash.slice(1)) ? location.hash.slice(1) : "notice";

function inputLabel(value) {
  if (value === null) return t(["Refund", "Remboursement"]);
  if (current() === "waiting") return value + " min";
  if (current() === "boarding" && value === 0) return t(["On time", "À l’heure"]);
  const prefix = value < 0 ? "−" : current() === "boarding" ? "+" : "";
  const n = Math.abs(value);
  if (current() === 'notice' && n >= 1440) return Math.floor(n / 1440) + t([" days", " j"]) + (n % 1440 ? " + " + n % 1440 + " min" : "");
  return prefix + Math.floor(n / 60) + " h " + String(n % 60).padStart(2, "0");
}

function outputLabel(value) {
  if (typeof value === "boolean") return value ? t(["Yes", "Oui"]) : t(["No", "Non"]);
  if (value === "ineligible") return t(["Ineligible", "Inadmissible"]);
  if (value === "unresolved") return t(["Open", "À préciser"]);
  if (current() === "waiting") return value + " min";
  return value.toLocaleString(french ? "fr-CA" : "en-CA", {
    style: "currency", currency: "CAD", maximumFractionDigits: 0
  });
}

function displayRows() {
  const page = pages[current()];
  const rows = scenarios[$("#variant-select").value || current()];
  const a = rows[$("#a").selectedIndex], b = rows[$("#b").selectedIndex];
  let changes = 0;
  const body = $("tbody");
  body.replaceChildren();
  page.fields.forEach((label, i) => {
    const tr = body.insertRow();
    const heading = document.createElement("th");
    heading.scope = "row";
    const different = a[i + 1] !== b[i + 1];
    heading.textContent = t(label) + (different ? " Δ" : "");
    tr.append(heading);
    if (different) {
      tr.className = "changed";
      changes++;
    }
    for (const row of [a, b]) tr.insertCell().textContent = outputLabel(row[i + 1]);
  });
  $('[role="status"]').textContent = t(["Δ Differences", "Δ Différences"]) + " · " + changes + " / " + page.fields.length;
}

function link(href, label) {
  const a = document.createElement("a");
  a.href = href;
  a.textContent = label;
  return a;
}

function render(keep = false) {
  const key = current(), p = pages[key];
  const indices = keep ? [$("#a").selectedIndex, $("#b").selectedIndex] : p.defaults;
  const variant = keep && $("#variant-select").value;
  document.documentElement.lang = french ? "fr-CA" : "en-CA";
  document.title = t(p.title) + " · Lean Canada";
  $("#instrument").textContent = t(["SOR/2019-150", "DORS/2019-150"]);
  $("#language").textContent = t(["Français", "English"]);
  $("#language").lang = french ? "en" : "fr";
  $("nav").ariaLabel = t(["Scenarios", "Cas"]);
  $("nav").replaceChildren(...Object.keys(pages).map((name, i) => {
    const a = link("#" + name, t(pages[name].title));
    const n = document.createElement("small");
    n.textContent = "0" + (i + 1);
    a.prepend(n);
    if (name === key) a.setAttribute("aria-current", "page");
    return a;
  }));
  $("#section").textContent = t(["APPR", "RPPA"]) + " · § " + p.sections;
  $("h1").textContent = t(p.question);
  $("#facts").textContent = t(p.facts);
  $("#variant").hidden = !p.variant;
  const select = $("#variant-select");
  select.replaceChildren();
  if (p.variant) {
    $("#variant span").textContent = t(p.variant[0]);
    select.add(new Option(t(p.variant[1]), key));
    select.add(new Option(t(p.variant[3]), p.variant[2]));
    if (variant) select.value = variant;
  }
  ["a", "b"].forEach((name, i) => {
    $("#label-" + name).textContent = name.toUpperCase() + " · " + t(p.label);
    const field = $("#" + name);
    field.replaceChildren(...scenarios[key].map(row => new Option(inputLabel(row[0]))));
    field.selectedIndex = indices[i];
  });
  $("#result").textContent = t(["Modeled outcome", "Résultat du modèle"]);
  $("#reset").textContent = t(["Reset", "Réinitialiser"]);
  $("h2").textContent = t(["What to look for", "À observer"]);
  $("#lesson").textContent = t(p.lesson);
  $("#limits").textContent = t(p.limits);
  $("summary").textContent = t(["Sources and Lean proofs", "Sources et preuves Lean"]);
  const evidence = $("#evidence");
  evidence.replaceChildren(link("../sources/SOR-2019-150.en.txt", "Air Passenger Protection Regulations"),
    link("../sources/DORS-2019-150.fr.txt", "Règlement sur la protection des passagers aériens"));
  if (p.source) evidence.append(link(p.source[1], p.source[0]));
  for (const [name, path] of Object.entries(proofs[key])) evidence.append(link(path, name));
  $("footer").textContent = t(["Lean 4 · July 2025 snapshot · Illustrative scenarios only. Fares and more favourable tariffs excluded. All amounts in CAD.",
    "Lean 4 · Texte de juillet 2025 · Cas illustratifs. Prix des billets et tarifs plus avantageux exclus. Montants en dollars canadiens."]);
  displayRows();
}

$("#reset").onclick = () => render();
$("#language").onclick = () => { french = !french; render(true); };
$(".controls").onchange = displayRows;
window.onhashchange = () => render();
render();
