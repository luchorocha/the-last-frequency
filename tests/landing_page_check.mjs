import assert from "node:assert/strict";
import { existsSync, readFileSync, statSync } from "node:fs";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import vm from "node:vm";

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const siteDir = path.join(repoRoot, "site");
const indexFile = path.join(siteDir, "index.html");
const workflowFile = path.join(repoRoot, ".github", "workflows", "pages.yml");
const repositoryUrl = "https://github.com/luuchorocha/the-last-frequency";
const pagesUrl = "https://luuchorocha.github.io/the-last-frequency/";

function readSiteFile(relativePath) {
	return readFileSync(path.join(siteDir, relativePath), "utf8");
}

function attrValues(html, attribute) {
	const expression = new RegExp(`\\b${attribute}\\s*=\\s*["']([^"']+)["']`, "gi");
	return [...html.matchAll(expression)].map((match) => match[1]);
}

function anchorHrefs(html) {
	return [...html.matchAll(/<a\b[^>]*\bhref\s*=\s*["']([^"']+)["'][^>]*>/gi)].map((match) => match[1]);
}

function metaContent(html, attribute, value) {
	const tags = html.match(/<meta\b[^>]*>/gi) ?? [];
	const expected = new RegExp(`\\b${attribute}\\s*=\\s*["']${value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}["']`, "i");
	for (const tag of tags) {
		if (!expected.test(tag)) {
			continue;
		}
		const content = tag.match(/\bcontent\s*=\s*["']([^"']*)["']/i);
		if (content) {
			return content[1];
		}
	}
	return null;
}

function stripTags(html) {
	return html.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim();
}

test("landing page exposes metadata, sections and calls to action", () => {
	assert.ok(existsSync(indexFile), "site/index.html must exist");
	const html = readFileSync(indexFile, "utf8");

	assert.match(html, /<!doctype html>/i);
	assert.match(html, /<html\s+lang=["']es["']>/i);
	assert.match(html, /<meta\s+name=["']viewport["']\s+content=["'][^"']*width=device-width/i);

	const title = html.match(/<title>([^<]+)<\/title>/i);
	assert.ok(title, "page must have a title");
	assert.match(title[1], /La Última Frecuencia/i);

	const description = metaContent(html, "name", "description");
	assert.ok(description && description.length >= 80, "description should be useful for search and social previews");
	assert.match(metaContent(html, "property", "og:title") ?? "", /La Última Frecuencia/i);
	assert.ok(metaContent(html, "property", "og:description"), "Open Graph description is required");
	assert.equal(metaContent(html, "property", "og:url"), pagesUrl);
	assert.equal(metaContent(html, "name", "twitter:card"), "summary_large_image");

	const canonical = html.match(/<link\s+rel=["']canonical["']\s+href=["']([^"']+)["']/i);
	assert.equal(canonical?.[1], pagesUrl);

	const h1s = [...html.matchAll(/<h1\b[^>]*>([\s\S]*?)<\/h1>/gi)];
	assert.equal(h1s.length, 1, "page should have exactly one h1");
	assert.match(stripTags(h1s[0][1]), /La Última Frecuencia/i);
	assert.match(html, /No deberías haber vuelto\./);
	assert.match(html, /88\.7\s*MHz/i);

	for (const sectionId of ["inicio", "senal", "misterio", "proyecto"]) {
		assert.match(html, new RegExp(`<section\\b[^>]*\\bid=["']${sectionId}["']`, "i"), `missing #${sectionId} section`);
	}
	assert.match(html, /<main\b[^>]*\bid=["']contenido["']/i, "missing main landmark");
	assert.match(html, /<header\b/i);
	assert.match(html, /<footer\b/i);
	assert.match(html, /href=["']#contenido["']/i, "missing skip link");
	assert.match(html, /href=["']#senal["']/i, "primary CTA should lead to the signal section");
	assert.ok(html.includes(repositoryUrl), "page should link to the project repository");
	assert.doesNotMatch(html, /lorem ipsum|placeholder/i);
	assert.doesNotMatch(html, /\bTODO\b/);
	const ogImage = metaContent(html, "property", "og:image");
	assert.equal(ogImage, `${pagesUrl}assets/images/og-image.jpg`);
});

test("all local landing page references resolve inside the Pages artifact", () => {
	assert.ok(existsSync(indexFile), "site/index.html must exist");
	const html = readFileSync(indexFile, "utf8");
	const stylesheet = readSiteFile("styles.css");
	const scripts = attrValues(html, "src");
	const localReferences = new Set();

	for (const reference of [...attrValues(html, "href"), ...scripts]) {
		if (/^(https?:|mailto:|tel:|data:)/i.test(reference) || reference.startsWith("#")) {
			continue;
		}
		localReferences.add(reference);
	}
	for (const match of stylesheet.matchAll(/url\((["']?)([^"')]+)\1\)/gi)) {
		const reference = match[2].trim();
		if (!/^(https?:|data:)/i.test(reference)) {
			localReferences.add(reference);
		}
	}

	assert.ok(localReferences.size >= 5, "page should reference its stylesheet, script, fonts and images");
	for (const reference of localReferences) {
		assert.doesNotMatch(reference, /^\//, `local reference must be relative for project Pages: ${reference}`);
		const cleanReference = reference.split(/[?#]/)[0];
		const resolved = path.resolve(siteDir, cleanReference);
		assert.ok(
			resolved.startsWith(`${siteDir}${path.sep}`),
			`reference escapes the site directory: ${reference}`,
		);
		assert.ok(existsSync(resolved), `missing local landing page asset: ${reference}`);
		assert.ok(statSync(resolved).isFile(), `landing page asset is not a file: ${reference}`);
	}

	const externalLinks = anchorHrefs(html).filter((href) => /^https?:/i.test(href));
	assert.ok(externalLinks.length > 0, "page should link to the public repository");
	for (const link of externalLinks) {
		assert.equal(link, repositoryUrl, `unexpected external link: ${link}`);
	}

	const ogImage = metaContent(html, "property", "og:image");
	assert.ok(ogImage?.startsWith(pagesUrl), "og:image must use the published Pages URL");
	const ogImageFile = path.join(siteDir, ogImage.slice(pagesUrl.length));
	assert.ok(existsSync(ogImageFile), "og:image must exist in the site artifact");
	assert.ok(statSync(ogImageFile).size > 20_000, "og:image should be a real social preview image");

	const scriptSources = [...html.matchAll(/<script\b[^>]*\bsrc\s*=\s*["']([^"']+)["'][^>]*>/gi)].map((match) => match[1]);
	assert.deepEqual(scriptSources, ["app.js"]);
	assert.equal([...html.matchAll(/<script\b/gi)].length, 1, "page should load a single external script");
	assert.match(html, /<script\b[^>]*\bsrc=["']app\.js["'][^>]*>\s*<\/script>/i, "app.js should not contain inline script");
	assert.ok(existsSync(path.join(siteDir, ".gdignore")), "site/.gdignore must keep Godot from importing web assets");
	const script = readSiteFile("app.js");
	assert.doesNotThrow(() => new vm.Script(script, { filename: "app.js" }), "app.js must be valid JavaScript");
	assert.doesNotMatch(script, /document\.write/);
});

test("radio tuner interaction has an accessible, no-JavaScript baseline", () => {
	assert.ok(existsSync(indexFile), "site/index.html must exist");
	const html = readFileSync(indexFile, "utf8");

	const button = html.match(/<button\b[^>]*\bid=["']radio-sintonizar["'][^>]*>/i);
	assert.ok(button, "missing tuner button");
	assert.match(button[0], /aria-pressed=["']false["']/i);
	assert.match(html, /id=["']radio-frecuencia["'][^>]*>[^<]*88\.7/i);
	const status = html.match(/id=["']radio-estado["'][^>]*>/i);
	assert.ok(status, "missing tuner status region");
	assert.match(status[0], /aria-live=["']polite["']/i);
	assert.match(html, /No deberías haber vuelto\./);
	assert.match(html, /<script\b[^>]*\bsrc=["']app\.js["'][^>]*\bdefer\b/i);
});

function createClassList() {
	const values = new Set();
	return {
		add: (...names) => names.forEach((name) => values.add(name)),
		remove: (...names) => names.forEach((name) => values.delete(name)),
		contains: (name) => values.has(name),
	};
}

function runTuner(reducedMotion) {
	const attributes = new Map();
	const widget = {
		classList: createClassList(),
		setAttribute: (name, value) => attributes.set(name, value),
		getAttribute: (name) => attributes.get(name) ?? null,
		removeAttribute: (name) => attributes.delete(name),
	};
	const label = { textContent: "Sintonizar" };
	const listeners = new Map();
	const button = {
		querySelector: () => label,
		closest: () => widget,
		addEventListener: (event, handler) => listeners.set(event, handler),
		setAttribute: (name, value) => attributes.set(`button:${name}`, value),
		getAttribute: (name) => attributes.get(`button:${name}`) ?? null,
	};
	const frequency = {
		textContent: "88.7 MHz",
		replaceChildren(...parts) {
			this.textContent = parts.map((part) => (typeof part === "string" ? part : part.textContent)).join("").trim();
		},
	};
	const status = { textContent: "Señal encontrada. La transmisión está activa." };
	const elements = {
		"radio-sintonizar": button,
		"radio-frecuencia": frequency,
		"radio-estado": status,
	};
	const timers = { interval: null, timeout: null };
	const windowStub = {
		matchMedia: () => ({ matches: reducedMotion }),
		setInterval: (callback) => {
			timers.interval = callback;
			return 1;
		},
		clearInterval: () => {
			timers.interval = null;
		},
		setTimeout: (callback) => {
			timers.timeout = callback;
			return 2;
		},
		clearTimeout: () => {
			timers.timeout = null;
		},
	};
	const documentStub = {
		getElementById: (id) => elements[id] ?? null,
		createElement: () => ({ textContent: "" }),
	};

	vm.runInNewContext(readSiteFile("app.js"), { window: windowStub, document: documentStub }, { filename: "app.js" });
	listeners.get("click")();
	return { attributes, button, frequency, label, status, timers, widget };
}

test("tuner scans the dial and settles on 88.7 MHz", () => {
	const tuner = runTuner(false);

	assert.equal(tuner.widget.classList.contains("is-tuning"), true);
	assert.equal(tuner.button.getAttribute("aria-pressed"), "true");
	assert.equal(tuner.widget.getAttribute("aria-busy"), "true");
	assert.equal(tuner.label.textContent, "Buscando señal…");

	for (let tick = 0; tick < 14; tick += 1) {
		tuner.timers.interval();
	}
	assert.equal(tuner.timers.interval, null, "scan should stop after sampling the dial");
	assert.equal(typeof tuner.timers.timeout, "function", "tuner should schedule settling on the signal");
	tuner.timers.timeout();

	assert.equal(tuner.widget.classList.contains("is-tuning"), false);
	assert.equal(tuner.widget.classList.contains("is-tuned"), true);
	assert.equal(tuner.widget.getAttribute("aria-busy"), null);
	assert.equal(tuner.button.getAttribute("aria-pressed"), "false");
	assert.equal(tuner.frequency.textContent, "88.7 MHz");
	assert.equal(tuner.label.textContent, "Sintonizar de nuevo");
	assert.equal(tuner.status.textContent, "Señal encontrada. «No deberías haber vuelto.»");
});

test("tuner respects reduced-motion preferences", () => {
	const tuner = runTuner(true);

	assert.equal(tuner.widget.classList.contains("is-tuning"), true);
	assert.equal(tuner.timers.interval, null, "reduced motion should skip the ticking dial");
	assert.equal(typeof tuner.timers.timeout, "function");
	tuner.timers.timeout();

	assert.equal(tuner.widget.classList.contains("is-tuned"), true);
	assert.equal(tuner.frequency.textContent, "88.7 MHz");
	assert.equal(tuner.status.textContent, "Señal encontrada. «No deberías haber vuelto.»");
});

test("GitHub Pages workflow validates and deploys the site from main", () => {
	assert.ok(existsSync(workflowFile), ".github/workflows/pages.yml must exist");
	const workflow = readFileSync(workflowFile, "utf8");

	assert.match(workflow, /name:\s*Deploy landing page to GitHub Pages/i);
	assert.match(workflow, /on:\s*[\s\S]*?push:\s*[\s\S]*?branches:\s*[\s\S]*?-\s*["']?main["']?/);
	assert.match(workflow, /workflow_dispatch:/);
	assert.match(workflow, /workflow_dispatch:\s*\n\s+inputs:\s*[\s\S]*?ref:\s*[\s\S]*?type:\s*string/);
	assert.match(workflow, /workflow_dispatch:\s*\n\s+inputs:\s*[\s\S]*?validate_only:\s*[\s\S]*?type:\s*boolean[\s\S]*?default:\s*false/);
	assert.match(workflow, /actions\/checkout@[\s\S]*?ref:\s*\$\{\{\s*inputs\.ref\s*\|\|\s*''\s*\}\}/);
	assert.match(workflow, /permissions:\s*[\s\S]*?contents:\s*read[\s\S]*?pages:\s*write[\s\S]*?id-token:\s*write/);
	assert.match(workflow, /concurrency:\s*[\s\S]*?group:\s*pages[\s\S]*?cancel-in-progress:\s*false/);

	const testStep = workflow.indexOf("node --test tests/landing_page_check.mjs");
	const uploadStep = workflow.indexOf("actions/upload-pages-artifact");
	assert.ok(testStep >= 0, "workflow must run the landing page validation tests");
	assert.ok(uploadStep > testStep, "tests must pass before the Pages artifact is uploaded");
	const validateGuards = workflow.match(
		/if:\s*\$\{\{\s*github\.event_name\s*!=\s*'workflow_dispatch'\s*\|\|\s*!inputs\.validate_only\s*\}\}/g,
	);
	assert.equal(
		validateGuards?.length,
		3,
		"configure-pages, upload-pages-artifact, and deploy must all respect validate_only",
	);
	assert.match(workflow, /actions\/configure-pages@/);
	assert.match(workflow, /actions\/upload-pages-artifact@[\s\S]*?path:\s*site/);
	assert.match(workflow, /actions\/deploy-pages@/);
	assert.match(workflow, /environment:\s*[\s\S]*?name:\s*github-pages/);
	assert.match(workflow, /needs:\s*build/);
});

test("README documents local preview and Pages deployment", () => {
	const readme = readFileSync(path.join(repoRoot, "README.md"), "utf8");
	assert.match(readme, /GitHub Pages/i);
	assert.match(readme, /site\//);
	assert.match(readme, /node --test tests\/landing_page_check\.mjs/);
	assert.match(readme, /python3 -m http\.server[^\n]*site/);
	assert.match(readme, /Run workflow/);
	assert.match(readme, /`ref`/);
	assert.match(readme, /`validate_only`/);
	assert.match(readme, /`github-pages`/);
});
