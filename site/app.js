(() => {
	const MIN_TENTHS = 875;
	const MAX_TENTHS = 900;
	const TARGET_TENTHS = 887;
	const STATIONS = [
		{
			tenths: 881,
			freq: "88.1",
			width: 2.5,
			label: "Interferencia exterior",
			status: "Lluvia contra el vidrio… algo se filtra en la banda.",
			src: "assets/audio/storm-rain.mp3",
			loop: true,
		},
		{
			tenths: 887,
			freq: "88.7",
			width: 3.0,
			label: "Señal principal",
			status: "Señal encontrada. «No deberías haber vuelto.»",
			src: "assets/audio/radio-warning.mp3",
			loop: false,
		},
		{
			tenths: 893,
			freq: "89.3",
			width: 2.5,
			label: "Mensaje interceptado",
			status: "«Brian… necesito que vuelvas a la casa de tus padres. Algo pasó ahí…»",
			src: "assets/audio/intro-call.mp3",
			loop: false,
		},
		{
			tenths: 898,
			freq: "89.8",
			width: 2.0,
			label: "Portadora residual",
			status: "«Debajo de ti… debajo de ti…»",
			src: "assets/audio/radio-under.mp3",
			loop: false,
		},
	];

	document.documentElement?.classList?.add("has-js");

	const formatMhz = (tenths) => (tenths / 10).toFixed(1);
	const setClass = (el, className, active) => {
		if (!el?.classList) {
			return;
		}
		if (active) {
			el.classList.add(className);
		} else {
			el.classList.remove(className);
		}
	};

	const initNavigation = () => {
		const toggle = document.querySelector?.("[data-nav-toggle]");
		const nav = document.getElementById("site-nav");
		if (!toggle || !nav) {
			return;
		}

		const header = toggle.closest?.("header");

		const setOpen = (open, restoreFocus = false) => {
			setClass(nav, "is-open", open);
			toggle.setAttribute("aria-expanded", open ? "true" : "false");
			toggle.setAttribute("aria-label", open ? "Cerrar menú de navegación" : "Abrir menú de navegación");
			if (!open && restoreFocus && typeof toggle.focus === "function") {
				toggle.focus();
			}
		};

		toggle.addEventListener("click", () => {
			const isOpen = toggle.getAttribute("aria-expanded") === "true";
			setOpen(!isOpen);
		});

		nav.querySelectorAll?.("a").forEach((link) => {
			link.addEventListener("click", () => {
				if (nav.classList.contains("is-open")) {
					setOpen(false);
				}
			});
		});

		document.addEventListener?.("keydown", (event) => {
			if (event.key === "Escape" && nav.classList.contains("is-open")) {
				setOpen(false, true);
			}
		});

		document.addEventListener?.("click", (event) => {
			if (!nav.classList.contains("is-open")) {
				return;
			}
			if (header && typeof header.contains === "function" && !header.contains(event.target)) {
				setOpen(false);
			}
		});

		window.addEventListener?.("resize", () => {
			if (window.innerWidth > 860 && nav.classList.contains("is-open")) {
				setOpen(false);
			}
		});
	};

	const createAudioEngine = () => {
		const AudioCtx = window.AudioContext || window.webkitAudioContext;
		const AudioCtor = typeof window.Audio === "function" ? window.Audio : null;
		let ctx = null;
		let noiseGain = null;
		let humGain = null;
		let noiseFilter = null;
		let activeClip = null;
		let activeSrc = "";
		let enabled = false;

		const ensureStaticGraph = () => {
			if (!AudioCtx || ctx) {
				return Boolean(ctx);
			}
			try {
				ctx = new AudioCtx();
				const length = ctx.sampleRate * 2;
				const buffer = ctx.createBuffer(1, length, ctx.sampleRate);
				const data = buffer.getChannelData(0);
				let last = 0;
				for (let i = 0; i < length; i += 1) {
					const white = Math.random() * 2 - 1;
					last = (last + 0.04 * white) / 1.04;
					data[i] = white * 0.55 + last * 1.4;
				}
				const source = ctx.createBufferSource();
				source.buffer = buffer;
				source.loop = true;

				noiseFilter = ctx.createBiquadFilter();
				noiseFilter.type = "bandpass";
				noiseFilter.frequency.value = 1100;
				noiseFilter.Q.value = 1.6;

				noiseGain = ctx.createGain();
				noiseGain.gain.value = 0;

				source.connect(noiseFilter);
				noiseFilter.connect(noiseGain);
				noiseGain.connect(ctx.destination);
				source.start();

				const hum = ctx.createOscillator();
				hum.type = "sine";
				hum.frequency.value = 120;
				humGain = ctx.createGain();
				humGain.gain.value = 0;
				hum.connect(humGain);
				humGain.connect(ctx.destination);
				hum.start();
				return true;
			} catch {
				ctx = null;
				return false;
			}
		};

		const stopClip = () => {
			if (activeClip) {
				try {
					activeClip.pause();
					activeClip.currentTime = 0;
				} catch {
					// Ignore audio cleanup issues in restricted contexts.
				}
				activeClip = null;
				activeSrc = "";
			}
		};

		const setEnabled = (nextEnabled) => {
			enabled = Boolean(nextEnabled);
			if (!enabled) {
				if (ctx && noiseGain && humGain) {
					noiseGain.gain.setTargetAtTime(0, ctx.currentTime, 0.04);
					humGain.gain.setTargetAtTime(0, ctx.currentTime, 0.04);
				}
				stopClip();
				return;
			}
			if (ensureStaticGraph() && ctx?.state === "suspended") {
				ctx.resume().catch(() => {});
			}
		};

		const updateMix = (tenths, station, strength, triggerPlayback = false) => {
			if (!enabled) {
				return;
			}
			if (ctx && noiseGain && humGain && noiseFilter) {
				const ratio = (tenths - MIN_TENTHS) / (MAX_TENTHS - MIN_TENTHS);
				noiseFilter.frequency.setTargetAtTime(550 + ratio * 1300, ctx.currentTime, 0.05);
				const staticLevel = Math.max(0.015, 0.095 * (1 - strength * 0.72));
				const humLevel = Math.max(0.004, 0.016 * (1 - strength * 0.6));
				noiseGain.gain.setTargetAtTime(staticLevel, ctx.currentTime, 0.05);
				humGain.gain.setTargetAtTime(humLevel, ctx.currentTime, 0.05);
			}

			if (!station || strength <= 0.15) {
				if (activeClip) {
					activeClip.volume = 0;
				}
				return;
			}

			if (triggerPlayback && AudioCtor) {
				if (activeSrc !== station.src || !activeClip) {
					stopClip();
					try {
						activeClip = new AudioCtor(station.src);
						activeClip.loop = Boolean(station.loop);
						activeClip.volume = Math.min(0.92, strength * 0.92);
						activeSrc = station.src;
						activeClip.play()?.catch?.(() => {});
					} catch {
						activeClip = null;
					}
				} else {
					activeClip.volume = Math.min(0.92, strength * 0.92);
					if (activeClip.paused && station.loop) {
						activeClip.play()?.catch?.(() => {});
					}
				}
			} else if (activeClip && activeSrc === station.src) {
				activeClip.volume = Math.min(0.92, strength * 0.92);
			}
		};

		const replayStation = (station, strength) => {
			if (!enabled || !station || !AudioCtor) {
				return;
			}
			stopClip();
			updateMix(station.tenths, station, strength, true);
		};

		return {
			isSupported: Boolean(AudioCtx || AudioCtor),
			isEnabled: () => enabled,
			setEnabled,
			updateMix,
			replayStation,
			stopClip,
		};
	};

	const initRadioTuner = () => {
		const button = document.getElementById("radio-sintonizar");
		const frequency = document.getElementById("radio-frecuencia");
		const status = document.getElementById("radio-estado");
		const widget = button?.closest("[data-radio]");

		if (!button || !frequency || !status || !widget) {
			return;
		}

		const label = button.querySelector("span");
		const reception = document.getElementById("radio-recepcion");
		const slider = document.getElementById("radio-dial");
		const prevBtn = document.getElementById("radio-prev");
		const nextBtn = document.getElementById("radio-next");
		const audioBtn = document.getElementById("radio-audio");
		const audioLabel = audioBtn?.querySelector("span");
		const presetButtons = [...(widget.querySelectorAll?.("[data-freq]") ?? [])];
		const reducedMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;
		const audio = createAudioEngine();

		let currentTenths = TARGET_TENTHS;
		let scanInterval = null;
		let settleTimeout = null;
		let dwellTimeout = null;

		const renderFrequency = (value) => {
			const unit = document.createElement("span");
			unit.textContent = "MHz";
			frequency.replaceChildren(`${value} `, unit);
		};

		const findStation = (tenths) => {
			let best = null;
			let bestDistance = Infinity;
			for (const station of STATIONS) {
				const distance = Math.abs(tenths - station.tenths);
				if (distance < bestDistance) {
					bestDistance = distance;
					best = station;
				}
			}
			if (!best) {
				return { station: null, distance: Infinity, strength: 0 };
			}
			const strength = Math.max(0, Math.min(1, 1 - bestDistance / best.width));
			return { station: best, distance: bestDistance, strength };
		};

		const clearTimers = () => {
			if (scanInterval !== null) {
				window.clearInterval(scanInterval);
				scanInterval = null;
			}
			if (settleTimeout !== null) {
				window.clearTimeout(settleTimeout);
				settleTimeout = null;
			}
			if (dwellTimeout !== null) {
				window.clearTimeout(dwellTimeout);
				dwellTimeout = null;
			}
		};

		const syncPresets = (tenths) => {
			for (const preset of presetButtons) {
				const target = Math.round(Number(preset.dataset?.freq) * 10);
				const active = target === tenths;
				setClass(preset, "is-active", active);
				preset.setAttribute("aria-pressed", active ? "true" : "false");
			}
		};

		const applyDial = (tenths, { triggerPlayback = false, immediate = false } = {}) => {
			currentTenths = Math.max(MIN_TENTHS, Math.min(MAX_TENTHS, Math.round(tenths)));
			const freqStr = formatMhz(currentTenths);
			renderFrequency(freqStr);
			if (slider) {
				slider.value = freqStr;
				slider.setAttribute("aria-valuetext", `${freqStr} megahercios`);
			}
			syncPresets(currentTenths);

			const { station, distance, strength } = findStation(currentTenths);
			const locked = Boolean(station && distance === 0);
			const interference = Boolean(station && !locked && strength > 0.15);

			widget.style?.setProperty?.("--signal", strength.toFixed(2));
			setClass(widget, "is-tuned", locked);

			if (reception) {
				if (locked) {
					reception.textContent = `SEÑAL · ${station.label}`;
				} else if (interference) {
					reception.textContent = "INTERFERENCIA";
				} else {
					reception.textContent = "ESTÁTICA";
				}
			}

			if (locked) {
				status.textContent = station.status;
			} else if (interference) {
				status.textContent = `Portadora débil cerca de ${station.freq} MHz… ajustá el dial.`;
			} else {
				status.textContent = `Sin señal en ${freqStr} MHz. Solo estática.`;
			}

			audio.updateMix(currentTenths, station, strength, immediate && locked && triggerPlayback);

			if (triggerPlayback && !immediate && locked) {
				if (dwellTimeout !== null) {
					window.clearTimeout(dwellTimeout);
				}
				dwellTimeout = window.setTimeout(() => {
					dwellTimeout = null;
					audio.replayStation(station, strength);
				}, 260);
			}
		};

		const settleOnSignal = () => {
			clearTimers();
			widget.classList.remove("is-tuning");
			widget.removeAttribute("aria-busy");
			button.setAttribute("aria-pressed", "false");
			if (label) {
				label.textContent = "Sintonizar de nuevo";
			}
			applyDial(TARGET_TENTHS, { triggerPlayback: true, immediate: true });
		};

		if (audioBtn) {
			if (!audio.isSupported) {
				audioBtn.disabled = true;
			}
			audioBtn.addEventListener("click", () => {
				const next = !audio.isEnabled();
				audio.setEnabled(next);
				audioBtn.setAttribute("aria-pressed", next ? "true" : "false");
				setClass(widget, "is-audio-active", next);
				if (audioLabel) {
					audioLabel.textContent = next ? "Sonido: Activo" : "Sonido: Apagado";
				}
				if (next) {
					const { station, strength, distance } = findStation(currentTenths);
					audio.updateMix(currentTenths, station, strength, distance === 0);
				}
			});
		}

		slider?.addEventListener("input", () => {
			clearTimers();
			widget.classList.remove("is-tuning");
			widget.removeAttribute("aria-busy");
			button.setAttribute("aria-pressed", "false");
			if (label) {
				label.textContent = "Sintonizar 88.7";
			}
			applyDial(Math.round(Number(slider.value) * 10), { triggerPlayback: true });
		});

		const stepDial = (delta) => {
			clearTimers();
			widget.classList.remove("is-tuning");
			widget.removeAttribute("aria-busy");
			button.setAttribute("aria-pressed", "false");
			applyDial(currentTenths + delta, { triggerPlayback: true });
		};

		prevBtn?.addEventListener("click", () => stepDial(-1));
		nextBtn?.addEventListener("click", () => stepDial(1));

		for (const preset of presetButtons) {
			preset.addEventListener("click", () => {
				clearTimers();
				widget.classList.remove("is-tuning");
				widget.removeAttribute("aria-busy");
				button.setAttribute("aria-pressed", "false");
				const target = Math.round(Number(preset.dataset?.freq) * 10);
				applyDial(target, { triggerPlayback: true, immediate: true });
			});
		}

		button.addEventListener("click", () => {
			if (widget.classList.contains("is-tuning")) {
				return;
			}

			clearTimers();
			widget.classList.remove("is-tuned");
			widget.classList.add("is-tuning");
			widget.setAttribute("aria-busy", "true");
			button.setAttribute("aria-pressed", "true");
			if (label) {
				label.textContent = "Buscando señal…";
			}

			if (reducedMotion) {
				status.textContent = "Sintonizando 88.7 MHz…";
				settleTimeout = window.setTimeout(settleOnSignal, 250);
				return;
			}

			let ticks = 0;
			status.textContent = "Barriendo el dial en busca de una portadora…";
			scanInterval = window.setInterval(() => {
				ticks += 1;
				const stepTenths = Math.floor(MIN_TENTHS + Math.random() * (MAX_TENTHS - MIN_TENTHS + 1));
				const value = formatMhz(stepTenths);
				renderFrequency(value);
				if (slider) {
					slider.value = value;
				}
				status.textContent = `Escaneando ${value} MHz…`;

				if (ticks >= 14) {
					window.clearInterval(scanInterval);
					scanInterval = null;
					settleTimeout = window.setTimeout(settleOnSignal, 220);
				}
			}, 85);
		});

		document.addEventListener?.("visibilitychange", () => {
			if (document.hidden && audio.isEnabled()) {
				audio.setEnabled(false);
				if (audioBtn) {
					audioBtn.setAttribute("aria-pressed", "false");
				}
				widget.classList.remove("is-audio-active");
				if (audioLabel) {
					audioLabel.textContent = "Sonido: Apagado";
				}
			}
		});
	};

	const initGallery = () => {
		const filterButtons = [...(document.querySelectorAll?.("[data-gallery-filter]") ?? [])];
		const items = [...(document.querySelectorAll?.("[data-gallery-item]") ?? [])];
		const countEl = document.getElementById("gallery-count");
		const lightbox = document.getElementById("gallery-lightbox");

		if (items.length === 0) {
			return;
		}

		const visibleItems = () => items.filter((item) => !item.hidden);

		const updateCount = () => {
			if (!countEl) {
				return;
			}
			const shown = visibleItems().length;
			countEl.textContent = `Mostrando ${shown} de ${items.length} piezas`;
		};

		for (const btn of filterButtons) {
			btn.addEventListener("click", () => {
				const category = btn.dataset?.galleryFilter ?? "all";
				for (const other of filterButtons) {
					other.setAttribute("aria-pressed", other === btn ? "true" : "false");
				}
				for (const item of items) {
					const matches = category === "all" || item.dataset?.category === category;
					item.hidden = !matches;
				}
				updateCount();
			});
		}

		if (!lightbox) {
			return;
		}

		const lbImg = document.getElementById("lightbox-image");
		const lbTitle = document.getElementById("lightbox-title");
		const lbCaption = document.getElementById("lightbox-caption");
		const lbCounter = document.getElementById("lightbox-counter");
		const lbPrev = document.getElementById("lightbox-prev");
		const lbNext = document.getElementById("lightbox-next");
		const lbClose = document.getElementById("lightbox-close");
		let activeIndex = 0;
		let lastTrigger = null;

		const renderLightbox = (index) => {
			const list = visibleItems();
			if (list.length === 0) {
				return;
			}
			activeIndex = (index + list.length) % list.length;
			const card = list[activeIndex];
			const img = card.querySelector("img");
			const title = card.querySelector(".media-card__title");
			const caption = card.querySelector(".media-card__caption");

			if (lbImg && img) {
				lbImg.src = img.getAttribute("src") ?? "";
				lbImg.alt = img.getAttribute("alt") ?? "";
			}
			if (lbTitle && title) {
				lbTitle.textContent = title.textContent;
			}
			if (lbCaption && caption) {
				lbCaption.textContent = caption.textContent;
			}
			if (lbCounter) {
				lbCounter.textContent = `${activeIndex + 1} / ${list.length}`;
			}
		};

		const closeLightbox = () => {
			if (typeof lightbox.close === "function" && lightbox.open) {
				lightbox.close();
			} else {
				lightbox.removeAttribute("open");
			}
			if (lastTrigger && typeof lastTrigger.focus === "function") {
				lastTrigger.focus();
			}
		};

		for (const item of items) {
			const trigger = item.querySelector?.("[data-lightbox-open]");
			trigger?.addEventListener("click", () => {
				const list = visibleItems();
				const idx = list.indexOf(item);
				lastTrigger = trigger;
				renderLightbox(idx >= 0 ? idx : 0);
				if (typeof lightbox.showModal === "function") {
					lightbox.showModal();
				} else {
					lightbox.setAttribute("open", "");
				}
			});
		}

		lbPrev?.addEventListener("click", () => renderLightbox(activeIndex - 1));
		lbNext?.addEventListener("click", () => renderLightbox(activeIndex + 1));
		lbClose?.addEventListener("click", closeLightbox);

		lightbox.addEventListener("click", (event) => {
			if (event.target === lightbox) {
				closeLightbox();
			}
		});

		lightbox.addEventListener("keydown", (event) => {
			if (event.key === "ArrowLeft") {
				event.preventDefault();
				renderLightbox(activeIndex - 1);
			} else if (event.key === "ArrowRight") {
				event.preventDefault();
				renderLightbox(activeIndex + 1);
			} else if (event.key === "Escape") {
				event.preventDefault();
				closeLightbox();
			}
		});
	};

	initNavigation();
	initRadioTuner();
	initGallery();

	const year = document.getElementById("year");
	if (year) {
		year.textContent = String(new Date().getFullYear());
	}
})();
