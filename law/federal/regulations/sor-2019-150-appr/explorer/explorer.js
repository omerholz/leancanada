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
const current = () => location.hash.slice(1).split("?")[0];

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
  $('#compare [role="status"]').textContent = t(["Δ Differences", "Δ Différences"]) + " · " + changes + " / " + page.fields.length;
}

// Public reading copy corresponding to this edition, independent of the PR branch.
// Refresh this revision if the findings or their linked evidence change.
const edition = "https://github.com/omerholz/leancanada/blob/37c1af531259f2b6fde0eb259411a0c945bb9152/" +
  "law/federal/regulations/sor-2019-150-appr/";

function link(href, label) {
  const a = document.createElement("a");
  a.href = document.documentElement.hasAttribute("data-portable") && href.startsWith("../")
    ? edition + href.slice(3) : href;
  a.textContent = label;
  return a;
}

function renderComparison(keep = false) {
  const key = current(), p = pages[key];
  const indices = keep ? [$("#a").selectedIndex, $("#b").selectedIndex] : p.defaults;
  const variant = keep && $("#variant-select").value;
  document.title = t(p.title) + " · Lean Canada";
  $("#comparisons").ariaLabel = t(["Scenarios", "Cas"]);
  $("#comparisons").replaceChildren(...Object.keys(pages).map((name, i) => {
    const a = link("#" + name, t(pages[name].title));
    const n = document.createElement("small");
    n.textContent = "0" + (i + 1);
    a.prepend(n);
    if (name === key) a.setAttribute("aria-current", "page");
    return a;
  }));
  $("#section").textContent = t(["APPR", "RPPA"]) + " · § " + p.sections;
  $("#compare h1").textContent = t(p.question);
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
  $("#compare h2").textContent = t(["What to look for", "À observer"]);
  $("#lesson").textContent = t(p.lesson);
  $("#limits").textContent = t(p.limits);
  $("#compare summary").textContent = t(["Sources and Lean proofs", "Sources et preuves Lean"]);
  const evidence = $("#evidence");
  evidence.replaceChildren(link("../sources/SOR-2019-150.en.txt", "Air Passenger Protection Regulations"),
    link("../sources/DORS-2019-150.fr.txt", "Règlement sur la protection des passagers aériens"));
  if (p.source) evidence.append(link(p.source[1], p.source[0]));
  for (const [name, path] of Object.entries(proofs[key])) evidence.append(link(path, name));
  displayRows();
}

$("#reset").onclick = () => renderComparison();
$(".controls").onchange = displayRows;

// New routes use #case/<finding>?lang=en&value=... and #review/<finding>.
// Original comparison bookmarks such as #tarmac retain their meaning.
function route(path, value) {
  const query = new URLSearchParams({lang: french ? "fr" : "en"});
  if (value !== undefined) query.set("value", value === null ? "refund" : value);
  return "#" + path + "?" + query;
}

function node(tag, text) {
  const el = document.createElement(tag);
  if (text !== undefined) el.textContent = text;
  return el;
}

function confidence(level) {
  return level === "veryHigh"
    ? t(["Very high confidence", "Confiance très élevée"])
    : t(["High confidence", "Confiance élevée"]);
}

function reviewLink(id) {
  return edition + t(["FINDINGS.md", "CONSTATS.md"]) + "#" + id;
}

// Never put a reader's local filesystem path on the clipboard.
function setShareLink(id, value) {
  const online = ["http:", "https:"].includes(location.protocol);
  $("#copy").textContent = online ? t(["Copy scenario link", "Copier le lien du scénario"])
    : t(["Copy GitHub link", "Copier le lien GitHub"]);
  $("#copied").textContent = "";
  $("#fallback-url").hidden = true;
  $("#fallback-url").ariaLabel = t(["Shareable link", "Lien à partager"]);
  $("#fallback-url").value = online ? new URL(route("case/" + id, value), location.href).href : reviewLink(id);
}

$("#copy").onclick = async () => {
  const input = $("#fallback-url");
  try {
    await navigator.clipboard.writeText(input.value);
    $("#copied").textContent = t(["Link copied", "Lien copié"]);
  } catch {
    input.hidden = false;
    input.select();
    $("#copied").textContent = t(["Copy the selected link", "Copiez le lien sélectionné"]);
  }
};

function sources(id, finding) {
  const content = document.createDocumentFragment();
  content.append(node("p", t(finding.evidence)), node("h3", t(["Regulatory wording", "Texte du règlement"])));
  for (const clause of excerpts[id]) {
    const pair = node("div");
    pair.className = "clauses";
    clause.text.forEach((text, i) => {
      const block = node("div");
      block.lang = i ? "fr-CA" : "en-CA";
      const file = i ? "DORS-2019-150.fr.txt" : "SOR-2019-150.en.txt";
      block.append(link("../sources/" + file + clause.lines, (i ? "FR" : "EN") + " · § " + clause.section),
        node("p", text));
      pair.append(block);
    });
    content.append(pair);
  }
  if (finding.source) {
    const [label, url, translated] = finding.source;
    content.append(link(french && translated ? translated : url, t(label)));
  }
  content.append(node("h3", t(["Lean proofs", "Preuves Lean"])));
  for (const [name, href] of Object.entries(proofs[finding.data || id])) {
    content.append(link(href, name));
  }
  return content;
}

function choiceLabel(finding, value) {
  if (finding.choices) return t(finding.choices[value]);
  return finding === findings.tarmac ? inputLabel(value) : outputLabel(value);
}

function outcomeLabel(finding, value, i) {
  if (typeof value === "boolean") return t(value ? finding.yes : finding.no);
  if (value === "unresolved") return t(["Amount unresolved", "Montant à préciser"]);
  const amount = outputLabel(value);
  if (i === 0) return amount;
  return amount + (finding.data === "boarding"
    ? t([" proposed", " proposés"]) : t([" hypothetical", " hypothétiques"]));
}

function selectValue(id, value) {
  const f = findings[id];
  const row = scenarios[f.data || id].find(r => r[0] === value);
  const answers = (f.columns || [1, 2]).map(col => row[col]);
  const different = answers[0] !== answers[1];
  const pair = $("#outcomes");
  pair.classList.toggle("different", different);
  pair.replaceChildren(...answers.map((result, i) => {
    const block = node("div");
    const phrase = node("p", t(f.phrases[i]));
    if (id === "fees" || id === "packages") phrase.lang = i ? "fr" : "en";
    block.append(node("h2", t(f.labels[i])), phrase, node("strong", outcomeLabel(f, result, i)));
    return block;
  }));
  $("#takeaway strong").textContent = t(different ? f.takeaway : f.agreement);
  $("#takeaway span").textContent = t(f.caveat);
  $("#options").querySelectorAll("button").forEach((button, i) => {
    button.setAttribute("aria-pressed", String(f.values[i] === value));
  });
  setShareLink(id, value);
}

function renderCase(id, requested, keep) {
  const f = findings[id];
  document.title = t(f.title) + " · Lean Canada";
  $("#topics").ariaLabel = t(["Findings", "Constats"]);
  $("#topics").replaceChildren(...Object.entries(findings).map(([key, item]) => {
    const a = link(route("case/" + key), t(item.tab));
    if (key === id) a.setAttribute("aria-current", "page");
    return a;
  }));
  $("#case-topic").textContent = "§ " + f.section + "  /  " + t(f.type).toUpperCase();
  $("#case-title").textContent = t(f.title);
  $("#case-facts").textContent = t(f.facts);
  $("#choice-label").textContent = t(f.field);
  $("#options").replaceChildren(...f.values.map(value => {
    const button = node("button", choiceLabel(f, value));
    button.onclick = () => {
      history.replaceState(null, "", route("case/" + id, value));
      selectValue(id, value);
    };
    return button;
  }));
  const selected = f.values.find(v => (v === null ? "refund" : String(v)) === requested);
  selectValue(id, selected === undefined ? f.initial : selected);
  $("#case-link").href = reviewLink(id);
  $("#case-link").textContent = t(["Read the finding on GitHub", "Lire le constat sur GitHub"]);
  if (!keep) $("#case-evidence").open = false;
  $("#case-evidence summary").textContent = t(["Evidence and confidence", "Sources et degré de confiance"]);
  $("#case-sources").replaceChildren(
    node("strong", confidence(f.confidence) + t([" · editorial assessment of the drafting issue",
      " · appréciation rédactionnelle du libellé"])),
    sources(id, f)
  );
}

function reviewItem(id, f, opened) {
  const details = node("details");
  details.name = "findings";
  details.open = id === opened;
  const summary = node("summary");
  const label = node("span");
  label.append(node("strong", t(f.heading)), node("small", t(f.type) + " · " + t(f.contrast)));
  summary.append(node("span", "§ " + f.section), label);
  const content = node("div");
  const tryIt = link(route("case/" + id), t(["Try this case →", "Essayer ce cas →"]));
  tryIt.className = "try";
  const actions = node("div");
  actions.className = "actions";
  actions.append(tryIt, link(reviewLink(id), t(["Full finding and proof", "Constat et preuve"])));
  content.append(node("p", t(f.evidence)), node("strong", t(f.question)), actions);
  details.append(summary, content);
  details.ontoggle = () => {
    if (!details.isConnected || $("#review-view").hidden) return;
    if (details.open || !$("#register details[open]")) {
      history.replaceState(null, "", route(details.open ? "review/" + id : "review"));
      $("#try-mode").href = route("case/" + id);
    }
  };
  return details;
}

function renderReview(opened) {
  const title = t(["Five questions for drafters", "Cinq questions de rédaction"]);
  document.title = title + " · Lean Canada";
  $("#review-topic").textContent = t(["Drafting review", "Examen du libellé"]);
  $("#review-view h1").textContent = title;
  $("#review-scope").textContent = t([
    "We rated explicit differences in a cutoff or list very high. A missing calculation or a difference that depends on interpretation rates high. These editorial judgments concern wording. Individual rights still require legal review.",
    "Notre confiance est très élevée quand une limite ou une liste diffère expressément, et élevée quand un calcul manque ou qu’une lecture est en cause. Cette appréciation porte sur le texte. Les droits individuels restent à déterminer."
  ]);
  const register = $("#register");
  register.replaceChildren();
  for (const level of ["veryHigh", "high"]) {
    const group = Object.entries(findings).filter(([, f]) => f.confidence === level);
    register.append(node("h2", confidence(level) + " · " + group.length));
    for (const [id, f] of group) register.append(reviewItem(id, f, opened));
  }
}

function render(keep = false) {
  const params = new URLSearchParams(location.hash.split("?")[1]);
  const lang = params.get("lang");
  if (lang === "en" || lang === "fr") french = lang === "fr";
  const [path, key] = current().split("/");
  const mode = Object.hasOwn(pages, current()) ? "compare" : path === "review" ? "review" : "try";
  const id = Object.hasOwn(findings, key) ? key : "tarmac";
  document.documentElement.lang = french ? "fr-CA" : "en-CA";
  $("#instrument").textContent = t(["APPR · July 2025", "RPPA · juillet 2025"]);
  $("#language").textContent = t(["Français", "English"]);
  $("#language").lang = french ? "en" : "fr";
  $("#modes").ariaLabel = t(["Views", "Vues"]);
  $("#try-mode").textContent = t(["Try a case", "Essayer un cas"]);
  $("#try-mode").href = route("case/" + id);
  $("#review-mode").textContent = t(["Review all five", "Les cinq constats"]);
  $("#review-mode").href = route(mode === "try" ? "review/" + id : "review");
  $("#compare-mode").textContent = t(["More comparisons", "Autres comparaisons"]);
  $("#compare-mode").href = route("notice");
  for (const a of $("#modes").children) {
    if (a.id === mode + "-mode") a.setAttribute("aria-current", "page");
    else a.removeAttribute("aria-current");
  }
  $("#case-view").hidden = mode !== "try";
  $("#review-view").hidden = mode !== "review";
  $("#compare").hidden = mode !== "compare";
  if (mode === "compare") renderComparison(keep);
  else if (mode === "review") renderReview(key);
  else renderCase(id, params.get("value"), keep);
  $("footer").textContent = t([
    "Lean 4 · SOR/2019-150 · July 2025 snapshot · Illustrative results in CAD. More favourable tariffs excluded. Legal review open.",
    "Lean 4 · DORS/2019-150 · Texte de juillet 2025 · Exemples en dollars canadiens. Tarifs plus avantageux exclus. Examen juridique indépendant à faire."
  ]);
}

$("#language").onclick = () => {
  french = !french;
  const params = new URLSearchParams(location.hash.split("?")[1]);
  params.set("lang", french ? "fr" : "en");
  history.replaceState(null, "", "#" + (current() || "case/tarmac") + "?" + params);
  render(true);
};
window.onhashchange = () => render();
render();
