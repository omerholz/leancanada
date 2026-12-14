// Optional offline browser regression test. Run with Node and Playwright installed.
const assert = require("node:assert/strict");
const { join } = require("node:path");
const { pathToFileURL } = require("node:url");
const { chromium } = require("playwright");

const explorer = pathToFileURL(process.argv[2] || join(__dirname, "../explorer/index.html")).href;
const defaults = { tarmac: 1, fees: 1, refund: 0, packages: 0, downgrade: 0 };

async function visit(page, hash, lang) {
  // Test direct entry independently of in-memory routing and language choices.
  await page.goto("about:blank");
  await page.goto(explorer + "#" + hash);
  assert.equal(await page.locator("html").getAttribute("lang"), lang + "-CA", hash);
}

async function checkWidth(page) {
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth),
    "Horizontal overflow on " + page.url());
}

function checkReadings(id, lang, results) {
  const en = lang === "en";
  if (id === "tarmac") {
    // Only minute 225 separates the strict and inclusive cutoffs.
    const yes = en ? "Offer required" : "Offre obligatoire";
    const no = en ? "No offer required" : "Offre non exigée";
    assert.deepEqual(results, [[no, no], [yes, no], [yes, yes]]);
  } else if (id === "fees") {
    const include = en ? "Include the fee" : "Frais à indiquer";
    const omit = en ? "No duty under (f)" : "Non exigé par f)";
    assert.deepEqual(results, [[include, include], [omit, include]]);
  } else if (id === "packages") {
    const rules = en ? "Ad rules apply" : "Règles applicables";
    const exempt = en ? "Ad exempt" : "Publicité exemptée";
    assert.deepEqual(results, [[rules, exempt], [exempt, exempt]]);
  } else if (id === "refund") {
    const [refund, ...priced] = results.flat();
    assert.equal(refund, en ? "Amount unresolved" : "Montant à préciser");
    for (const amount of priced) assert.equal(amount.replace(/\D/g, ""), "900");
  } else {
    assert.deepEqual(results.flat().map(v => v.replace(/\D/g, "")), ["800", "1200", "600", "1200"]);
  }
}

async function finding(page, id, lang) {
  await visit(page, "case/" + id + "?lang=" + lang, lang);
  const choices = page.locator("#options button");
  const pressed = page.locator('#options button[aria-pressed="true"]');
  const outcomes = page.locator("#outcomes strong");
  assert.equal(await choices.count(), id === "tarmac" ? 3 : 2);
  assert.equal(await pressed.innerText(), await choices.nth(defaults[id]).innerText());
  if (id === "tarmac") assert.match(await pressed.innerText(), /3\s*h\s*45/);
  const links = await page.locator("#case-evidence a").evaluateAll(as => as.map(a => a.href).join(" "));
  assert.match(links, /\.lean#L\d+/);
  assert.match(links, /SOR-2019-150/);
  assert.match(links, /DORS-2019-150/);
  await page.click("#case-evidence summary");
  assert.ok(await page.locator("#case-evidence [lang=en-CA]").count() > 0);
  assert.ok(await page.locator("#case-evidence [lang=fr-CA]").count() > 0);
  await checkWidth(page);
  await page.click("#case-evidence summary");
  // Denied clipboard permission must still provide a public address, never a local path.
  await page.click("#copy");
  const fallback = page.locator("#fallback-url");
  assert.ok(await fallback.isVisible());
  const shared = new URL(await fallback.inputValue());
  assert.equal(shared.origin, "https://github.com");
  assert.equal(shared.hash, "#" + id);
  assert.ok(shared.pathname.endsWith(lang === "en" ? "/FINDINGS.md" : "/CONSTATS.md"));
  const results = [];
  for (const button of await choices.all()) {
    await button.click();
    assert.equal(await pressed.innerText(), await button.innerText());
    assert.equal(await outcomes.count(), 2);
    results.push(await outcomes.allInnerTexts());
    await checkWidth(page);
  }
  checkReadings(id, lang, results);
  // Persist a non-default input even when the last option was the default.
  const other = defaults[id] === 0 ? 1 : 0;
  await choices.nth(other).click();
  const chosen = await pressed.innerText();
  await page.reload();
  assert.equal(await pressed.innerText(), chosen);
  assert.deepEqual(await outcomes.allInnerTexts(), results[other]);
  assert.equal(await page.locator("html").getAttribute("lang"), lang + "-CA");
  await page.click("#language");
  const nextLang = lang === "en" ? "fr-CA" : "en-CA";
  await page.waitForSelector('html[lang="' + nextLang + '"]');
  await page.reload();
  assert.equal(await page.locator("html").getAttribute("lang"), nextLang);
  assert.equal(await choices.nth(other).getAttribute("aria-pressed"), "true");
}

async function review(page, lang) {
  await visit(page, "review", lang);
  const items = page.locator("#register details");
  assert.equal(await items.count(), 5);
  const linked = [];
  for (const item of await items.all()) {
    if (!await item.evaluate(d => d.open)) await item.locator("summary").click();
    const link = item.locator("a.try");
    assert.ok(await link.isVisible());
    linked.push(await link.evaluate(a => a.hash.split("?")[0]));
    await checkWidth(page);
  }
  assert.deepEqual(linked, Object.keys(defaults).map(id => "#case/" + id));
}

async function comparison(page, id, lang) {
  await visit(page, id, lang);
  const table = page.locator("tbody");
  const original = await table.innerText();
  assert.ok(original.trim().length > 0);
  const variant = page.locator("#variant-select");
  if (await variant.isVisible()) {
    await variant.selectOption({ index: 1 });
    assert.notEqual(await table.innerText(), original);
  }
  await page.selectOption("#b", { index: await page.locator("#a").evaluate(el => el.selectedIndex) });
  assert.equal(await page.locator("tr.changed").count(), 0);
  await page.click("#reset");
  assert.equal(await table.innerText(), original);
  await checkWidth(page);
}

async function main() {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
  try {
    const errors = [];
    for (const lang of ["en", "fr"]) {
      const page = await browser.newPage({ locale: lang + "-CA" });
      await page.addInitScript(() => Object.defineProperty(navigator, "clipboard", { value: undefined }));
      page.setDefaultTimeout(5000);
      page.on("pageerror", error => errors.push(page.url() + " " + error));
      for (const width of [320, 1200]) {
        await page.setViewportSize({ width, height: 900 });
        await review(page, lang);
        for (const id of Object.keys(defaults)) await finding(page, id, lang);
        for (const id of ["notice", "large", "estimate", "boarding", "knockOn", "waiting", "tarmac"]) {
          await comparison(page, id, lang);
        }
      }
      await page.close();
    }
    assert.deepEqual(errors, []);
    console.log("Explorer checks passed in English and French at 320 and 1200 px");
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
