// Optional poster export. The underlying decisions come from scripts/Export.lean.
import { createRequire } from 'node:module'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const require = createRequire(import.meta.url)
const { chromium } = require('playwright')

function posters(french, scenarios) {
  const tr = (en, fr) => french ? fr : en
  const money = n => tr('$' + n.toLocaleString('en-CA'), n.toLocaleString('fr-CA') + ' $')
  const time = n => `${Math.floor(n / 60)} h ${String(n % 60).padStart(2, '0')}`
  const row = (key, minute) => scenarios[key].find(r => r[0] === minute)
  const tag = (color, text) => `<span><i class="${color}"></i>${text}</span>`
  const yes = tr('Yes', 'Oui'), no = tr('No', 'Non')

  function forecast() {
    const [low, high] = [359, 360].map(n => row('estimate', n)[2])
    const points = [358, 359, 360, 361].map(n => row('estimate', n))
    if (high - low !== 900 || points[0][2] !== low || points[3][2] !== high) throw Error('Revisit the forecast step')
    return `<div class="measure">${tr('Final minimum compensation', 'Indemnité minimale finale')} · CAD</div>
      <svg role="img" aria-label="${points.map(([t,,m]) => time(t)+' — '+money(m)).join(', ')}" viewBox="0 0 1056 334">
        <path class="guide" d="M8 58H1048 M8 221H1048"/>
        <path class="step" d="M8 221H660"/>
        <path class="step red" d="M660 221V58H1048"/>
        ${points.map(([t,,m], i) => {
          const x = 132 + i * 264, y = m === low ? 221 : 58
          return `<path class="tick" d="M${x} 221V261"/>
            <circle cx="${x}" cy="${y}" r="14" class="${m === low ? 'teal' : 'red'}"/>
            <text x="${x}" y="310" class="time">${time(t)}</text>`
        }).join('')}
        <text x="320" y="176" class="price teal">${money(low)}</text>
        <text x="856" y="176" class="price red">${money(high)}</text>
        <circle cx="660" cy="221" r="12" style="fill:var(--paper);stroke:var(--teal);stroke-width:6"/>
      </svg>
      <div class="axis">${tr('Forecast arrival delay', 'Retard prévu à l’arrivée')}</div>`
  }

  function duties() {
    const care = tr('Care due', 'Aide requise'), none = tr('No care due', 'Aide non requise')
    const cell = ([,food,hotel,amount,rebook]) => {
      if (!rebook || food !== hotel) throw Error('Revisit the cancellation comparison')
      return `<td><b class="${food ? 'teal' : ''}">${food ? care : none}</b>
        <span class="${amount === 'ineligible' ? '' : 'red'}">${amount === 'ineligible' ? tr('No compensation', 'Aucune indemnité') : money(amount)}</span></td>`
    }
    return `<div class="measure">${tr('Care and minimum compensation by notice period', 'Aide et indemnité minimale selon le préavis')}</div>
      <table class="duties">
        <thead><tr><th>${tr('Notice before departure', 'Préavis avant le départ')}</th>
          <th>${time(719)}</th><th>${time(720)}</th></tr></thead>
        <tbody>${['notice', 'safety'].map((key, i) => `<tr><th>${i ? tr('Required for safety', 'Nécessaire à la sécurité') : tr('Ordinary cancellation', 'Annulation ordinaire')}</th>
          ${cell(row(key, 719))}${cell(row(key, 720))}</tr>`).join('')}</tbody>
      </table>`
  }

  function premiums() {
    const colors = ['red', 'teal', 'navy']
    const amounts = [359, 360, 540].map(n => ['boarding', 'large', 'small'].map(k => row(k, n)[1]))
    const max = Math.max(...amounts.flat())
    // Only the first large-carrier pair attains the stated ratio.
    const ratios = amounts.flatMap(([denied, large, small]) => [denied / large, denied / small])
    if (ratios[0] !== 2.25 || ratios.slice(1).some(r => r <= 2.25)) throw Error('Revisit the minimum ratio')
    const tiers = tr(['3 h to 5 h 59', '6 h to 8 h 59', '9 h or more'], ['3 h à 5 h 59', '6 h à 8 h 59', '9 h ou plus'])
    return `<div class="legend">
      ${tag('red', tr('Denied boarding', 'Refus d’embarquement'))}
      ${tag('teal', tr('Delay · large airline', 'Retard · gros transporteur'))}
      ${tag('navy', tr('Delay · small airline', 'Retard · petit transporteur'))}</div>
      ${amounts.map((group, i) => `<div class="group"><b>${tiers[i]}</b>
        <div>${group.map((m, j) => `<div class="bar"><i class="${colors[j]}" style="width:${m * 100 / max}%"></i>${money(m)}</div>`).join('')}</div></div>`).join('')}`
  }

  function tarmac() {
    const rows = [224, 225, 226].map(n => row('tarmac', n))
    if (rows.some(([n, strict, inclusive]) => (strict !== inclusive) !== (n === 225))) {
      throw Error('Revisit the tarmac cutoff')
    }
    return `<div class="measure">${tr('Must the airline offer to let passengers off?', 'Faut-il offrir aux passagers de débarquer ?')}</div>
      <table class="runway"><colgroup><col><col><col class="focus"><col></colgroup>
        <thead><tr><th>${tr('Forecast time from door closure to takeoff', 'Décollage prévu après la fermeture des portes')}</th>
          ${rows.map(([t]) => `<th>${time(t)}</th>`).join('')}</tr></thead>
        <tbody>${[1, 2].map(i => `<tr><th>${i === 1 ?
          tr('Regulation', 'Règlement') : tr('Guide’s explanation', 'Explication du guide')}
          <small>${i === 1 ? tr('Before 3 h 45', 'Avant 3 h 45') : tr('By 3 h 45', 'Au plus tard à 3 h 45')}</small></th>
          ${rows.map(r => `<td class="${r[i] ? 'teal' : ''}">${r[i] ? yes : no}</td>`).join('')}</tr>`).join('')}</tbody>
      </table>`
  }

  const pages = [
    {
      title: tr('The <em>$900</em> minute', 'La minute à <em>900 $</em>'),
      intro: tr('Two passengers arrive five hours late after being denied boarding. The airline based each payment or written confirmation on a different arrival forecast.',
        'Après un refus d’embarquement, deux passagers arrivent cinq heures en retard. Le transporteur a utilisé des prévisions différentes pour verser ou confirmer par écrit les indemnités.'),
      chart: forecast(),
      lesson: tr('<strong>One minute can double the minimum.</strong> The model uses the longer of the estimated and actual delays. Lean proves one extra forecast minute can add at most $900.',
        '<strong>Une minute peut doubler le minimum.</strong> Le modèle compare le retard prévu au retard réel et retient le plus long. Lean démontre qu’une minute de plus dans la prévision ajoute au plus 900 $.'),
      sections: tr('s. 20(3)–(5)', 'par. 20(3) à (5)'), proof: 'forecastSensitivity'
    },
    {
      title: tr('One delay, <em>four outcomes</em>', 'Un retard, <em>quatre résultats</em>'),
      intro: tr('A large airline cancels a flight for a reason within its control. In every case, passengers wait overnight, get the same rebooking and arrive 12 hours late.',
        'Un gros transporteur annule un vol pour une raison qui lui est attribuable. Dans les quatre cas, les passagers attendent toute la nuit, prennent le même vol de remplacement et arrivent 12 heures en retard.'),
      chart: duties(),
      lesson: tr('<strong>One extra minute of notice removes the duty of care.</strong> Here the airline can provide meals, drinks, communication, lodging and transfers without any further delay.',
        '<strong>Une minute de préavis de plus supprime l’obligation d’aide.</strong> Ici, le transporteur peut offrir repas, boissons, communications, hébergement et transport sans retard supplémentaire.'),
      sections: tr('ss. 11, 12, 14, 17, 19', 'art. 11, 12, 14, 17 et 19'), proof: 'independentDuties'
    },
    {
      title: tr('At least <em>2.25×</em> as much', 'Un rapport d’au moins <em>2,25</em>'),
      intro: tr('Two passengers arrive with the same delay of at least three hours. One was denied boarding. The other’s flight was delayed or cancelled.',
        'Pour un même retard à l’arrivée d’au moins trois heures, le minimum en cas de refus d’embarquement vaut au moins 2,25 fois celui prévu pour un retard ou une annulation.'),
      chart: premiums(),
      lesson: tr('<strong>The denied boarding minimum is at least 2.25 times as high.</strong> Only one comparison reaches that limit. For a large airline in the first tier, $900 ÷ $400 = 2.25.',
        '<strong>Un seul cas atteint cette limite.</strong> Chez un gros transporteur, pour un retard de trois heures à moins de six heures, 900 $ divisés par 400 $ donnent exactement 2,25.'),
      sections: tr('ss. 19(1), 20(1)', 'par. 19(1) et 20(1)'), proof: 'boardingPremium'
    },
    {
      title: tr('The gap at <em>3 h 45</em>', 'L’écart à <em>3 h 45</em>'),
      intro: tr('Three hours after the doors close at a Canadian airport, the plane is still on the ground. Passengers can safely get off and the airline can continue providing care.',
        'Trois heures après la fermeture des portes dans un aéroport canadien, l’avion est encore au sol. Les passagers peuvent débarquer en sécurité et le transporteur peut maintenir les services.'),
      chart: tarmac(),
      lesson: tr('<strong>The two readings differ only at 3 h 45.</strong> The agency guide includes that minute in the exception. Its annex matches the stricter regulation, which prevails.',
        '<strong>Les deux lectures divergent uniquement à 3 h 45.</strong> L’explication du guide anglais inclut cette minute dans l’exception. Son annexe reprend le règlement, qui a préséance.'),
      sections: tr('s. 9(2)', 'par. 9(2)'), proof: 'issue_14_takeoff_boundary'
    }
  ]
  const source = 'https://github.com/justicecanada/laws-lois-xml/blob/c9cac9129b7dd42752ea5b0c62202c283c10a416/' +
    tr('eng/regulations/SOR-2019-150.xml', 'fra/reglements/DORS-2019-150.xml')
  const guide = 'https://otc-cta.gc.ca/eng/publication/tarmac-delay-standards-treatment-and-disembarkation-a-guide'
  const mark = `<svg width="63" height="44" viewBox="0 0 63 44" aria-hidden="true"><path d="M0 3h62L52 14H12ZM16 18h33L39 29H27ZM30 33h9l-5 6Z" fill="currentColor"/></svg>`
  return pages.map((p,i) => `<article class="poster p${i+1}">
    <header>${mark}<b>LEAN CANADA</b><span>${tr('Air passenger protection', 'Protection des passagers aériens')}</span><strong>0${i+1} / 04</strong></header>
    <div class="art" style="background-position:50% -${i*300 + 2}px"></div>
    <main><h1>${p.title}</h1><p class="intro">${p.intro}</p>
      <section class="chart">${p.chart}</section>
      <p class="lesson">${p.lesson}</p>
    </main>
    <footer>
      <div><b><a href="${source}">${tr('APPR', 'RPPA')} · ${p.sections}</a>${i === 3 ?
        ` · <a href="${guide}">${tr('CTA guide §4', 'Guide de l’OTC, §4')}</a>` : ''}</b><code>Lean 4 / ${p.proof}</code></div>
      <div>${tr('July 2025 text', 'Texte de juillet 2025')} · ${i === 3 ?
        tr('Single takeoff forecast at the three-hour mark', 'Une seule prévision au seuil de trois heures') : i === 2 ?
        tr('Eligible arrivals · CAD before any payment adjustment', 'Arrivées admissibles · CAD avant ajustement') :
        tr('Conditional minimums in CAD · Other requirements assumed', 'Minimums en CAD · Autres conditions remplies')}</div>
    </footer>
  </article>`).join('')
}

async function render(browser, output){
  const scenarios = JSON.parse(readFileSync(new URL('../explorer/results.js', output), 'utf8')
    .split('const scenarios = ')[1].split(';')[0])
  const font = (name, weights, file) => `@font-face {
    font-family: ${name}; font-weight: ${weights};
    src: url(data:font/woff2;base64,${readFileSync(require.resolve(file)).toString('base64')})
  }`
  const style = [
    font('DM', '100 900', '@fontsource-variable/dm-sans/files/dm-sans-latin-standard-normal.woff2'),
    font('Plex', '600', '@fontsource/ibm-plex-mono/files/ibm-plex-mono-latin-600-normal.woff2'),
    font('Fraunces', '100 900', '@fontsource-variable/fraunces/files/fraunces-latin-standard-normal.woff2'),
    `.art { background-image:url(data:image/jpeg;base64,${readFileSync(new URL('airports.jpg',output)).toString('base64')}) }`,
    readFileSync(new URL('style.css', output), 'utf8'),
  ].join('\n')
  const page = await browser.newPage({viewport:{width:1200,height:1500}})
  for (const lang of ['en', 'fr']) {
    const fr = lang === 'fr'
    const title = fr ? 'Protection des passagers aériens' : 'Air passenger protection'
    const content = `<!doctype html><html lang="${lang}-CA"><head><meta charset="UTF-8">
      <title>${title} · Lean Canada</title><style>${style}</style></head><body>${posters(fr, scenarios)}</body></html>`
    await page.setContent(content)
    await page.evaluate(() => document.fonts.ready)
    // A headline wider than the column makes Chromium scale down every printed page.
    const overflow = await page.evaluate(() => Array.from(document.querySelectorAll('article')).findIndex(el => {
      const box = sel => el.querySelector(sel).getBoundingClientRect()
      const range = document.createRange()
      range.selectNodeContents(el.querySelector('h1'))
      const chart = el.querySelector('.chart').lastElementChild.getBoundingClientRect()
      return range.getBoundingClientRect().width > box('main').width ||
        box('footer').bottom > el.getBoundingClientRect().bottom ||
        chart.bottom >= box('.lesson').top || box('.intro').right > box('main').right
    }))
    if (overflow !== -1) throw Error(`${lang}, page ${overflow + 1} overflows`)
    const names = ['forecast', 'care', 'boarding', 'tarmac']
    const file = name => fileURLToPath(new URL(name, output))
    for (let i = 0; i < names.length; i++) {
      await page.locator('article').nth(i).screenshot({path: file(`${i+1}-${names[i]}-${lang}.png`)})
    }
    // 1200 × 1500 px at 150 ppi gives 8 × 10 inches.
    await page.pdf({
      path: file(fr ? 'rppa-fr.pdf' : 'appr-en.pdf'),
      printBackground: true, preferCSSPageSize: true, scale: 96 / 150, tagged: true, outline: true
    })
    if (!fr) {
      await page.addStyleTag({content: `body {
        display: grid; grid-template-columns: 1200px 1200px; gap: 16px;
        zoom: .5; background: #e2ded4;
      }`})
      await page.evaluate(() => window.scrollTo(0, 0))
      await page.screenshot({
        type: 'jpeg', quality: 93, path: file('preview.jpg'),
        clip: {x: 0, y: 0, width: 1208, height: 1508}
      })
    }
  }
}

const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH })
try {
  await render(browser, new URL('./', import.meta.url))
} finally {
  await browser.close()
}
