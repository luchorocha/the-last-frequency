(() => {
	const TARGET_FREQUENCY = "88.7";
	const button = document.getElementById("radio-sintonizar");
	const frequency = document.getElementById("radio-frecuencia");
	const status = document.getElementById("radio-estado");
	const widget = button?.closest("[data-radio]");

	if (button && frequency && status && widget) {
		const label = button.querySelector("span");
		const reducedMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;
		let scanInterval = null;
		let settleTimeout = null;

		const renderFrequency = (value) => {
			const unit = document.createElement("span");
			unit.textContent = "MHz";
			frequency.replaceChildren(`${value} `, unit);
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
		};

		const settleOnSignal = () => {
			clearTimers();
			renderFrequency(TARGET_FREQUENCY);
			widget.classList.remove("is-tuning");
			widget.classList.add("is-tuned");
			widget.removeAttribute("aria-busy");
			button.setAttribute("aria-pressed", "false");
			if (label) {
				label.textContent = "Sintonizar de nuevo";
			}
			status.textContent = "Señal encontrada. «No deberías haber vuelto.»";
		};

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
				const value = (87.1 + Math.random() * 2.8).toFixed(1);
				renderFrequency(value);
				status.textContent = `Escaneando ${value} MHz…`;

				if (ticks >= 14) {
					window.clearInterval(scanInterval);
					scanInterval = null;
					settleTimeout = window.setTimeout(settleOnSignal, 220);
				}
			}, 85);
		});
	}

	const year = document.getElementById("year");
	if (year) {
		year.textContent = String(new Date().getFullYear());
	}
})();
