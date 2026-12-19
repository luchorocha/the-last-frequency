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
const allowedExternalUrls = new Set([repositoryUrl, `${repositoryUrl}/releases`]);
const pagesUrl = "https://luuchorocha.github.io/the-last-frequency/";
const htmlPages = [
	{ file: "index.html", expectedUrl: pagesUrl, public: true },
	{ file: "galeria.html", expectedUrl: `${pagesUrl}galeria.html`, public: true },
	{ file: "descargas.html", expectedUrl: `${pagesUrl}descargas.html`, public: true },
	{ file: "desarrollo.html", expectedUrl: `${pagesUrl}desarrollo.html`, public: true },
	{ file: "404.html", expectedUrl: null, public: false },
];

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
	const html = readSiteFile("index.html");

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

test("all public pages share consistent landmarks, mobile menu markup and metadata", () => {
	for (const page of htmlPages) {
		const pagePath = path.join(siteDir, page.file);
		assert.ok(existsSync(pagePath), `site/${page.file} must exist`);
		const html = readSiteFile(page.file);

		assert.match(html, /<!doctype html>/i, `${page.file}: missing doctype`);
		assert.match(html, /<html\s+lang=["']es["']>/i, `${page.file}: missing lang="es"`);
		assert.match(html, /<meta\s+name=["']viewport["']\s+content=["'][^"']*width=device-width/i, `${page.file}: missing viewport`);

		const title = html.match(/<title>([^<]+)<\/title>/i);
		assert.ok(title && /La Última Frecuencia/i.test(title[1]), `${page.file}: title must mention La Última Frecuencia`);

		const description = metaContent(html, "name", "description");
		assert.ok(description && description.length >= 60, `${page.file}: description is too short`);

		const h1s = [...html.matchAll(/<h1\b[^>]*>([\s\S]*?)<\/h1>/gi)];
		assert.equal(h1s.length, 1, `${page.file}: must have exactly one h1`);

		assert.match(html, /<header\b/i, `${page.file}: missing header`);
		assert.match(html, /<nav\b[^>]*\bid=["']site-nav["']/i, `${page.file}: missing #site-nav`);
		assert.match(html, /<button\b[^>]*\bdata-nav-toggle\b[^>]*\baria-controls=["']site-nav["']/i, `${page.file}: missing mobile nav toggle`);
		assert.match(html, /<main\b[^>]*\bid=["']contenido["']/i, `${page.file}: missing main#contenido`);
		assert.match(html, /<footer\b/i, `${page.file}: missing footer`);
		assert.match(html, /href=["']#contenido["']/i, `${page.file}: missing skip link`);

		const scriptSources = [...html.matchAll(/<script\b[^>]*\bsrc\s*=\s*["']([^"']+)["'][^>]*>/gi)].map((match) => match[1]);
		assert.deepEqual(scriptSources, ["app.js"], `${page.file}: must load only app.js`);
		assert.equal([...html.matchAll(/<script\b/gi)].length, 1, `${page.file}: must not contain inline scripts`);
		assert.match(html, /<script\b[^>]*\bsrc=["']app\.js["'][^>]*\bdefer\b/i, `${page.file}: app.js must be deferred`);

		for (const target of ["index.html", "galeria.html", "descargas.html", "desarrollo.html"]) {
			assert.match(html, new RegExp(`href=["']${target.replace(".", "\\.")}["']`, "i"), `${page.file}: missing link to ${target}`);
		}

		if (page.public) {
			const canonical = html.match(/<link\s+rel=["']canonical["']\s+href=["']([^"']+)["']/i);
			assert.equal(canonical?.[1], page.expectedUrl, `${page.file}: canonical URL mismatch`);
			assert.equal(metaContent(html, "property", "og:url"), page.expectedUrl, `${page.file}: og:url mismatch`);
			assert.match(
				html,
				new RegExp(`<a\\b[^>]*href=["']${page.file.replace(".", "\\.")}["'][^>]*aria-current=["']page["']`, "i"),
				`${page.file}: active nav item must carry aria-current="page"`,
			);
		} else {
			assert.equal(metaContent(html, "name", "robots"), "noindex", `${page.file}: 404 should set noindex`);
		}

		assert.doesNotMatch(html, /lorem ipsum|placeholder/i, `${page.file}: contains placeholder text`);
		assert.doesNotMatch(html, /\bTODO\b/, `${page.file}: contains TODO marker`);
	}

	assert.ok(existsSync(path.join(siteDir, "sitemap.xml")), "site/sitemap.xml must exist");
	assert.ok(existsSync(path.join(siteDir, "robots.txt")), "site/robots.txt must exist");
	const sitemap = readSiteFile("sitemap.xml");
	for (const page of htmlPages.filter((entry) => entry.public)) {
		assert.ok(sitemap.includes(`<loc>${page.expectedUrl}</loc>`), `sitemap.xml missing ${page.expectedUrl}`);
	}
});

test("public site preserves narrative confidentiality and avoids story spoilers", () => {
	const forbiddenPatterns = [
		/(?<!\p{L})Mara(?!\p{L})/iu,
		/(?<!\p{L})Valentina(?!\p{L})/iu,
		/(?<!\p{L})hija de Brian(?!\p{L})/iu,
		/(?<!\p{L})su hija(?!\p{L})/iu,
		/no me contestes/iu,
		/detrás del marco/iu,
		/botón oculto/iu,
	];

	for (const file of [...htmlPages.map((entry) => entry.file), "app.js"]) {
		const content = readSiteFile(file);
		for (const pattern of forbiddenPatterns) {
			assert.doesNotMatch(content, pattern, `${file} leaked spoiler matching ${pattern}`);
		}
	}
});

test("all local site references resolve inside the Pages artifact", () => {
	const stylesheet = readSiteFile("styles.css");
	const script = readSiteFile("app.js");
	const localReferences = new Set();

	for (const page of htmlPages) {
		const html = readSiteFile(page.file);
		for (const reference of [...attrValues(html, "href"), ...attrValues(html, "src")]) {
			if (/^(https?:|mailto:|tel:|data:)/i.test(reference) || reference.startsWith("#")) {
				continue;
			}
			localReferences.add(reference);
		}
		const externalLinks = anchorHrefs(html).filter((href) => /^https?:/i.test(href));
		assert.ok(externalLinks.length > 0, `${page.file} should link to the public repository`);
		for (const link of externalLinks) {
			assert.ok(allowedExternalUrls.has(link), `${page.file}: unexpected external link ${link}`);
		}
	}

	for (const match of stylesheet.matchAll(/url\((["']?)([^"')]+)\1\)/gi)) {
		const reference = match[2].trim();
		if (!/^(https?:|data:)/i.test(reference)) {
			localReferences.add(reference);
		}
	}
	for (const match of script.matchAll(/\bsrc:\s*["']([^"']+)["']/gi)) {
		localReferences.add(match[1]);
	}

	assert.ok(localReferences.size >= 12, "site should reference stylesheets, scripts, fonts, screenshots and audio");
	for (const reference of localReferences) {
		assert.doesNotMatch(reference, /^\//, `local reference must be relative for project Pages: ${reference}`);
		const cleanReference = reference.split(/[?#]/)[0];
		const resolved = path.resolve(siteDir, cleanReference);
		assert.ok(
			resolved.startsWith(`${siteDir}${path.sep}`),
			`reference escapes the site directory: ${reference}`,
		);
		assert.ok(existsSync(resolved), `missing local site asset: ${reference}`);
		assert.ok(statSync(resolved).isFile(), `site asset is not a file: ${reference}`);
	}

	const ogImage = metaContent(readSiteFile("index.html"), "property", "og:image");
	assert.ok(ogImage?.startsWith(pagesUrl), "og:image must use the published Pages URL");
	const ogImageFile = path.join(siteDir, ogImage.slice(pagesUrl.length));
	assert.ok(existsSync(ogImageFile), "og:image must exist in the site artifact");
	assert.ok(statSync(ogImageFile).size > 20_000, "og:image should be a real social preview image");

	assert.ok(existsSync(path.join(siteDir, ".gdignore")), "site/.gdignore must keep Godot from importing web assets");
	assert.doesNotThrow(() => new vm.Script(script, { filename: "app.js" }), "app.js must be valid JavaScript");
	assert.doesNotMatch(script, /document\.write/);
	assert.doesNotMatch(stylesheet, /\.site-header nav a:not\(\.nav-github\)\s*\{\s*display:\s*none/i, "mobile links must not be permanently hidden");
});

test("radio tuner interaction has an accessible, no-JavaScript baseline", () => {
	assert.ok(existsSync(indexFile), "site/index.html must exist");
	const html = readSiteFile("index.html");

	const button = html.match(/<button\b[^>]*\bid=["']radio-sintonizar["'][^>]*>/i);
	assert.ok(button, "missing tuner button");
	assert.match(button[0], /aria-pressed=["']false["']/i);
	assert.match(html, /id=["']radio-frecuencia["'][^>]*>[^<]*88\.7/i);
	assert.match(html, /<input\b[^>]*\bid=["']radio-dial["'][^>]*\bmin=["']87\.5["'][^>]*\bmax=["']90\.0["']/i);
	assert.match(html, /<button\b[^>]*\bid=["']radio-audio["'][^>]*\baria-pressed=["']false["']/i);
	const status = html.match(/id=["']radio-estado["'][^>]*>/i);
	assert.ok(status, "missing tuner status region");
	assert.match(status[0], /aria-live=["']polite["']/i);
	assert.match(html, /No deberías haber vuelto\./);
});

function createClassList() {
	const values = new Set();
	return {
		add: (...names) => names.forEach((name) => values.add(name)),
		remove: (...names) => names.forEach((name) => values.delete(name)),
		contains: (name) => values.has(name),
	};
}

function createStubElement(initial = {}) {
	const attributes = new Map();
	const listeners = new Map();
	const styleProps = new Map();
	return {
		...initial,
		classList: createClassList(),
		dataset: initial.dataset ?? {},
		style: {
			setProperty: (key, value) => styleProps.set(key, value),
			getProperty: (key) => styleProps.get(key) ?? null,
		},
		setAttribute: (name, value) => attributes.set(name, String(value)),
		getAttribute: (name) => attributes.get(name) ?? null,
		removeAttribute: (name) => attributes.delete(name),
		addEventListener: (event, handler) => listeners.set(event, handler),
		dispatch: (event, payload = {}) => listeners.get(event)?.(payload),
		querySelector: initial.querySelector ?? (() => null),
		querySelectorAll: initial.querySelectorAll ?? (() => []),
		closest: initial.closest ?? (() => null),
	};
}

function runTuner(reducedMotion) {
	const label = { textContent: "Sintonizar" };
	const audioLabel = { textContent: "Sonido: Apagado" };
	const presets = ["88.1", "88.7", "89.3", "89.8"].map((freq) =>
		createStubElement({ dataset: { freq } }),
	);
	const widget = createStubElement({
		querySelectorAll: (selector) => (selector === "[data-freq]" ? presets : []),
	});
	const button = createStubElement({
		querySelector: () => label,
		closest: () => widget,
	});
	const frequency = {
		textContent: "88.7 MHz",
		replaceChildren(...parts) {
			this.textContent = parts.map((part) => (typeof part === "string" ? part : part.textContent)).join("").trim();
		},
	};
	const reception = { textContent: "SEÑAL · Señal principal" };
	const status = { textContent: "Señal encontrada. La transmisión está activa." };
	const slider = createStubElement({ value: "88.7" });
	const prevBtn = createStubElement();
	const nextBtn = createStubElement();
	const audioBtn = createStubElement({
		querySelector: () => audioLabel,
	});
	const elements = {
		"radio-sintonizar": button,
		"radio-frecuencia": frequency,
		"radio-estado": status,
		"radio-recepcion": reception,
		"radio-dial": slider,
		"radio-prev": prevBtn,
		"radio-next": nextBtn,
		"radio-audio": audioBtn,
	};
	const timers = { interval: null, timeout: null };
	const docListeners = new Map();
	const windowStub = {
		innerWidth: 1280,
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
		addEventListener: () => {},
	};
	const documentStub = {
		documentElement: createStubElement(),
		getElementById: (id) => elements[id] ?? null,
		querySelector: () => null,
		querySelectorAll: () => [],
		createElement: () => ({ textContent: "" }),
		addEventListener: (event, handler) => docListeners.set(event, handler),
	};

	vm.runInNewContext(readSiteFile("app.js"), { window: windowStub, document: documentStub }, { filename: "app.js" });
	return {
		audioBtn,
		audioLabel,
		button,
		docListeners,
		frequency,
		label,
		nextBtn,
		presets,
		prevBtn,
		reception,
		slider,
		status,
		timers,
		widget,
	};
}

test("tuner scans the dial and settles on 88.7 MHz", () => {
	const tuner = runTuner(false);
	tuner.button.dispatch("click");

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
	tuner.button.dispatch("click");

	assert.equal(tuner.widget.classList.contains("is-tuning"), true);
	assert.equal(tuner.timers.interval, null, "reduced motion should skip the ticking dial");
	assert.equal(typeof tuner.timers.timeout, "function");
	tuner.timers.timeout();

	assert.equal(tuner.widget.classList.contains("is-tuned"), true);
	assert.equal(tuner.frequency.textContent, "88.7 MHz");
	assert.equal(tuner.status.textContent, "Señal encontrada. «No deberías haber vuelto.»");
});

test("tuner supports stepping, slider input, station presets and audio fallback", () => {
	const tuner = runTuner(false);

	assert.equal(tuner.audioBtn.disabled, true, "audio toggle should disable gracefully when Web Audio is unavailable");

	tuner.nextBtn.dispatch("click");
	assert.equal(tuner.frequency.textContent, "88.8 MHz");
	assert.equal(tuner.reception.textContent, "INTERFERENCIA");

	tuner.slider.value = "87.5";
	tuner.slider.dispatch("input");
	assert.equal(tuner.frequency.textContent, "87.5 MHz");
	assert.equal(tuner.reception.textContent, "ESTÁTICA");

	const preset893 = tuner.presets.find((item) => item.dataset.freq === "89.3");
	preset893.dispatch("click");
	assert.equal(tuner.frequency.textContent, "89.3 MHz");
	assert.equal(tuner.reception.textContent, "SEÑAL · Mensaje interceptado");
	assert.equal(preset893.getAttribute("aria-pressed"), "true");
	assert.match(tuner.status.textContent, /necesito que vuelvas/);
});

test("mobile navigation drawer opens, closes on Escape and resets on wide resize", () => {
	const navLinks = [createStubElement(), createStubElement()];
	let focusCount = 0;
	const header = { contains: () => false };
	const nav = createStubElement({
		querySelectorAll: () => navLinks,
	});
	const toggle = createStubElement({
		closest: () => header,
		focus: () => {
			focusCount += 1;
		},
	});
	const docListeners = new Map();
	const winListeners = new Map();
	const documentElement = createStubElement();
	const windowStub = {
		innerWidth: 390,
		matchMedia: () => ({ matches: false }),
		addEventListener: (event, handler) => winListeners.set(event, handler),
	};
	const documentStub = {
		documentElement,
		getElementById: (id) => (id === "site-nav" ? nav : null),
		querySelector: (selector) => (selector === "[data-nav-toggle]" ? toggle : null),
		querySelectorAll: () => [],
		addEventListener: (event, handler) => docListeners.set(event, handler),
	};

	vm.runInNewContext(readSiteFile("app.js"), { window: windowStub, document: documentStub }, { filename: "app.js" });
	assert.equal(documentElement.classList.contains("has-js"), true);

	toggle.dispatch("click");
	assert.equal(nav.classList.contains("is-open"), true);
	assert.equal(toggle.getAttribute("aria-expanded"), "true");

	docListeners.get("keydown")({ key: "Escape" });
	assert.equal(nav.classList.contains("is-open"), false);
	assert.equal(toggle.getAttribute("aria-expanded"), "false");
	assert.equal(focusCount, 1);

	toggle.dispatch("click");
	assert.equal(nav.classList.contains("is-open"), true);
	windowStub.innerWidth = 1024;
	winListeners.get("resize")();
	assert.equal(nav.classList.contains("is-open"), false);
});

test("gallery filters items and navigates lightbox cleanly", () => {
	const makeCard = (category, src, titleText, captionText) => {
		let focusCount = 0;
		const trigger = createStubElement({
			focus: () => {
				focusCount += 1;
			},
		});
		const img = createStubElement();
		img.setAttribute("src", src);
		img.setAttribute("alt", titleText);
		const title = { textContent: titleText };
		const caption = { textContent: captionText };
		return {
			card: createStubElement({
				hidden: false,
				dataset: { category },
				querySelector: (selector) => {
					if (selector === "[data-lightbox-open]") return trigger;
					if (selector === "img") return img;
					if (selector === ".media-card__title") return title;
					if (selector === ".media-card__caption") return caption;
					return null;
				},
			}),
			trigger,
			getFocusCount: () => focusCount,
		};
	};

	const engineCard = makeCard("engine", "assets/images/screens/yard-porch.webp", "Llegada", "Patio");
	const artCard = makeCard("artwork", "assets/images/hero.webp", "Portada", "Radio");
	const filterAll = createStubElement({ dataset: { galleryFilter: "all" } });
	const filterEngine = createStubElement({ dataset: { galleryFilter: "engine" } });
	const countEl = { textContent: "" };
	const lbImg = { src: "", alt: "" };
	const lbTitle = { textContent: "" };
	const lbCaption = { textContent: "" };
	const lbCounter = { textContent: "" };
	const lbPrev = createStubElement();
	const lbNext = createStubElement();
	const lbClose = createStubElement();
	const lightbox = createStubElement({
		open: false,
		showModal() {
			this.open = true;
		},
		close() {
			this.open = false;
		},
	});
	const elements = {
		"gallery-count": countEl,
		"gallery-lightbox": lightbox,
		"lightbox-image": lbImg,
		"lightbox-title": lbTitle,
		"lightbox-caption": lbCaption,
		"lightbox-counter": lbCounter,
		"lightbox-prev": lbPrev,
		"lightbox-next": lbNext,
		"lightbox-close": lbClose,
	};
	const documentStub = {
		documentElement: createStubElement(),
		getElementById: (id) => elements[id] ?? null,
		querySelector: () => null,
		querySelectorAll: (selector) => {
			if (selector === "[data-gallery-filter]") return [filterAll, filterEngine];
			if (selector === "[data-gallery-item]") return [engineCard.card, artCard.card];
			return [];
		},
		addEventListener: () => {},
	};
	const windowStub = {
		innerWidth: 1280,
		matchMedia: () => ({ matches: false }),
		addEventListener: () => {},
	};

	vm.runInNewContext(readSiteFile("app.js"), { window: windowStub, document: documentStub }, { filename: "app.js" });

	filterEngine.dispatch("click");
	assert.equal(engineCard.card.hidden, false);
	assert.equal(artCard.card.hidden, true);
	assert.equal(countEl.textContent, "Mostrando 1 de 2 piezas");

	filterAll.dispatch("click");
	assert.equal(artCard.card.hidden, false);
	assert.equal(countEl.textContent, "Mostrando 2 de 2 piezas");

	engineCard.trigger.dispatch("click");
	assert.equal(lightbox.open, true);
	assert.equal(lbCounter.textContent, "1 / 2");
	assert.equal(lbTitle.textContent, "Llegada");

	lbNext.dispatch("click");
	assert.equal(lbCounter.textContent, "2 / 2");
	assert.equal(lbTitle.textContent, "Portada");

	lightbox.dispatch("keydown", { key: "Escape", preventDefault: () => {} });
	assert.equal(lightbox.open, false);
	assert.equal(engineCard.getFocusCount(), 1);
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
